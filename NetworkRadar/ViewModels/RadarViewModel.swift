import Combine
import Foundation
import UIKit

enum ScanMode: String, CaseIterable, Identifiable {
    case all
    case bluetooth
    case localNetwork
    case wifi

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "Tout"
        case .bluetooth: return "Bluetooth"
        case .localNetwork: return "LAN"
        case .wifi: return "Wi‑Fi"
        }
    }

    var icon: String {
        switch self {
        case .all: return "circle.grid.3x3.fill"
        case .bluetooth: return "dot.radiowaves.left.and.right"
        case .localNetwork: return "network"
        case .wifi: return "wifi"
        }
    }
}

enum SignalSort: String, CaseIterable, Identifiable {
    case proximity
    case name
    case recent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .proximity: return "Proximité"
        case .name: return "Nom"
        case .recent: return "Récent"
        }
    }
}

@MainActor
final class RadarViewModel: ObservableObject {
    @Published private(set) var signals: [NetworkSignal] = []
    @Published var scanMode: ScanMode = .all
    @Published var sortMode: SignalSort = .proximity
    @Published var selectedSignal: NetworkSignal?
    @Published var isScanning = false
    @Published var showWiFiLimitationBanner = true
    @Published var hasCompletedOnboarding = false

    let bleScanner = BLEScannerService()
    let bonjourDiscovery = BonjourDiscoveryService()
    let wifiInfo = WiFiInfoService()

    private var staleTimer: Timer?
    private var previousTrends: [String: ProximityTrend] = [:]

    var needsPermissions: Bool {
        !hasCompletedOnboarding
    }

    var filteredSignals: [NetworkSignal] {
        let filtered: [NetworkSignal]
        switch scanMode {
        case .all:
            filtered = signals
        case .bluetooth:
            filtered = signals.filter { $0.kind == .bluetooth }
        case .localNetwork:
            filtered = signals.filter { $0.kind == .bonjour }
        case .wifi:
            filtered = signals.filter { $0.kind == .wifi }
        }

        switch sortMode {
        case .proximity:
            return filtered.sorted { $0.strength > $1.strength }
        case .name:
            return filtered.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .recent:
            return filtered.sorted { $0.lastSeen > $1.lastSeen }
        }
    }

    var approachingCount: Int {
        signals.filter { $0.trend == .approaching }.count
    }

    var recedingCount: Int {
        signals.filter { $0.trend == .receding }.count
    }

    init() {
        wireServices()
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        startScanning()
    }

    func requestPermissions() {
        wifiInfo.requestAccess()
        if bleScanner.bluetoothReady {
            bleScanner.startScanning()
        }
    }

    func startScanning() {
        isScanning = true
        bleScanner.startScanning()
        bonjourDiscovery.startDiscovery()
        wifiInfo.requestAccess()

        staleTimer?.invalidate()
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.pruneStaleSignals()
                self?.syncWiFiSignal()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        staleTimer = timer
    }

    func stopScanning() {
        isScanning = false
        bleScanner.stopScanning()
        bonjourDiscovery.stopDiscovery()
        wifiInfo.stopMonitoring()
        staleTimer?.invalidate()
        staleTimer = nil
    }

    func toggleScanning() {
        if isScanning { stopScanning() } else { startScanning() }
    }

    private func wireServices() {
        bleScanner.onSignalUpdate = { [weak self] id, name, rssi in
            self?.upsertSignal(
                id: "ble-\(id)",
                name: name,
                subtitle: "Bluetooth · \(rssi) dBm",
                kind: .bluetooth,
                rawValue: Double(rssi),
                higherIsCloser: true,
                transform: ProximityEngine.rssiToStrength
            )
        }

        bonjourDiscovery.onHostDiscovered = { [weak self] id, name, latency in
            self?.upsertSignal(
                id: "bonjour-\(id)",
                name: name,
                subtitle: String(format: "Réseau local · %.0f ms", latency),
                kind: .bonjour,
                rawValue: latency,
                higherIsCloser: false,
                transform: ProximityEngine.latencyToStrength
            )
        }
    }

    private func syncWiFiSignal() {
        guard let ssid = wifiInfo.currentSSID else { return }
        let bssid = wifiInfo.currentBSSID ?? "BSSID inconnu"
        upsertSignal(
            id: "wifi-current",
            name: ssid,
            subtitle: "Connecté · \(bssid)",
            kind: .wifi,
            rawValue: 85,
            higherIsCloser: true,
            transform: { _ in 85 }
        )
    }

    private func upsertSignal(
        id: String,
        name: String,
        subtitle: String,
        kind: SignalKind,
        rawValue: Double,
        higherIsCloser: Bool,
        transform: (Double) -> Double
    ) {
        let strength = transform(rawValue)
        let index = signals.firstIndex { $0.id == id }

        if let index {
            var signal = signals[index]
            signal.history = ProximityEngine.appendReading(strength, to: signal.history)
            signal.strength = strength
            signal.trend = ProximityEngine.trend(from: signal.history, higherIsCloser: higherIsCloser)
            signal.lastSeen = Date()
            signal.subtitle = subtitle
            signals[index] = signal
            triggerHapticIfNeeded(for: signal)
        } else {
            let history = ProximityEngine.appendReading(strength, to: [])
            let signal = NetworkSignal(
                id: id,
                name: name,
                subtitle: subtitle,
                kind: kind,
                strength: strength,
                trend: .unknown,
                history: history,
                lastSeen: Date()
            )
            signals.append(signal)
        }
    }

    private func triggerHapticIfNeeded(for signal: NetworkSignal) {
        let previous = previousTrends[signal.id]
        previousTrends[signal.id] = signal.trend

        guard previous != signal.trend else { return }
        guard signal.trend == .approaching || signal.trend == .receding else { return }

        let generator = UIImpactFeedbackGenerator(style: signal.trend == .approaching ? .medium : .soft)
        generator.impactOccurred()
    }

    private func pruneStaleSignals() {
        let cutoff = Date().addingTimeInterval(-12)
        signals.removeAll { $0.kind != .wifi && $0.lastSeen < cutoff }
    }
}

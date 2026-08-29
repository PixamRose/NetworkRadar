import CoreLocation
import Foundation
import NetworkExtension

@MainActor
final class WiFiInfoService: NSObject, ObservableObject {
    @Published private(set) var currentSSID: String?
    @Published private(set) var currentBSSID: String?
    @Published private(set) var locationAuthorized = false
    @Published private(set) var locationDenied = false

    private let locationManager = CLLocationManager()
    private var refreshTimer: Timer?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }

    func requestAccess() {
        locationManager.requestWhenInUseAuthorization()
    }

    func startMonitoring() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshCurrentNetwork()
            }
        }
        refreshCurrentNetwork()
    }

    func stopMonitoring() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    func refreshCurrentNetwork() {
        NEHotspotNetwork.fetchCurrent { [weak self] network in
            Task { @MainActor in
                self?.currentSSID = network?.ssid
                self?.currentBSSID = network?.bssid
            }
        }
    }
}

extension WiFiInfoService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .authorizedAlways, .authorizedWhenInUse:
                locationAuthorized = true
                locationDenied = false
                startMonitoring()
            case .denied, .restricted:
                locationAuthorized = false
                locationDenied = true
            case .notDetermined:
                locationAuthorized = false
                locationDenied = false
            @unknown default:
                break
            }
        }
    }
}

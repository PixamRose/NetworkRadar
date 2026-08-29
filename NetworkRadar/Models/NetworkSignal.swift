import Foundation

enum SignalKind: String, CaseIterable, Sendable {
    case bluetooth
    case bonjour
    case wifi

    var label: String {
        switch self {
        case .bluetooth: return "Bluetooth"
        case .bonjour: return "Réseau local"
        case .wifi: return "Wi‑Fi"
        }
    }

    var icon: String {
        switch self {
        case .bluetooth: return "dot.radiowaves.left.and.right"
        case .bonjour: return "network"
        case .wifi: return "wifi"
        }
    }
}

enum ProximityTrend: String, Sendable {
    case approaching
    case receding
    case stable
    case unknown

    var label: String {
        switch self {
        case .approaching: return "Tu t'approches"
        case .receding: return "Tu t'éloignes"
        case .stable: return "Stable"
        case .unknown: return "En attente"
        }
    }

    var icon: String {
        switch self {
        case .approaching: return "arrow.down.forward.circle.fill"
        case .receding: return "arrow.up.backward.circle.fill"
        case .stable: return "equal.circle.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }

    var accentName: String {
        switch self {
        case .approaching: return "approach"
        case .receding: return "recede"
        case .stable: return "stable"
        case .unknown: return "unknown"
        }
    }
}

struct SignalReading: Sendable {
    let value: Double
    let date: Date
}

struct NetworkSignal: Identifiable, Sendable, Equatable {
    let id: String
    let name: String
    var subtitle: String
    let kind: SignalKind
    var strength: Double
    var trend: ProximityTrend
    var history: [SignalReading]
    var lastSeen: Date

    var strengthPercent: Int {
        Int(strength.clamped(to: 0...100).rounded())
    }

    var distanceLabel: String {
        switch strengthPercent {
        case 80...100: return "Très proche"
        case 55..<80: return "Proche"
        case 30..<55: return "Moyen"
        case 10..<30: return "Loin"
        default: return "Très loin"
        }
    }

    static func == (lhs: NetworkSignal, rhs: NetworkSignal) -> Bool {
        lhs.id == rhs.id
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

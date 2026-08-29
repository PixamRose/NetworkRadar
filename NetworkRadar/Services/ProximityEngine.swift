import Foundation

enum ProximityEngine {
    private static let window: TimeInterval = 4.0
    private static let slopeThreshold = 1.8

    static func rssiToStrength(_ rssi: Double) -> Double {
        let clamped = Int(rssi.rounded()).clamped(to: -100 ... -30)
        return ((Double(clamped) + 100) / 70) * 100
    }

    static func latencyToStrength(_ milliseconds: Double) -> Double {
        let clamped = milliseconds.clamped(to: 1 ... 500)
        return (1 - (clamped - 1) / 499) * 100
    }

    static func trend(from history: [SignalReading], higherIsCloser: Bool) -> ProximityTrend {
        let cutoff = Date().addingTimeInterval(-window)
        let recent = history.filter { $0.date >= cutoff }
        guard recent.count >= 3 else { return .unknown }

        let firstHalf = recent.prefix(recent.count / 2)
        let secondHalf = recent.suffix(recent.count / 2)
        guard !firstHalf.isEmpty, !secondHalf.isEmpty else { return .unknown }

        let firstAvg = firstHalf.map(\.value).reduce(0, +) / Double(firstHalf.count)
        let secondAvg = secondHalf.map(\.value).reduce(0, +) / Double(secondHalf.count)
        let delta = secondAvg - firstAvg
        let effectiveDelta = higherIsCloser ? delta : -delta

        if effectiveDelta > slopeThreshold { return .approaching }
        if effectiveDelta < -slopeThreshold { return .receding }
        return .stable
    }

    static func appendReading(_ value: Double, to history: [SignalReading], maxCount: Int = 24) -> [SignalReading] {
        var updated = history + [SignalReading(value: value, date: Date())]
        if updated.count > maxCount {
            updated.removeFirst(updated.count - maxCount)
        }
        return updated
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

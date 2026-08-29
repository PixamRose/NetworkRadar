import SwiftUI

struct SignalCardView: View {
    let signal: NetworkSignal
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(RadarTheme.trendColor(signal.trend).opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: signal.kind.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(RadarTheme.trendColor(signal.trend))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(signal.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(signal.subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: signal.trend.icon)
                        Text(signal.trend.label)
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundStyle(RadarTheme.trendColor(signal.trend))

                    SignalStrengthBar(strength: signal.strength, trend: signal.trend)
                        .frame(width: 72, height: 6)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(RadarTheme.cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(RadarTheme.trendColor(signal.trend).opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct SignalStrengthBar: View {
    let strength: Double
    let trend: ProximityTrend

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(RadarTheme.trendColor(trend))
                    .frame(width: geo.size.width * strength / 100)
            }
        }
    }
}

import SwiftUI

struct SignalDetailSheet: View {
    let signal: NetworkSignal
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                RadarBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: signal.kind.icon)
                                        .foregroundStyle(RadarTheme.accent)
                                    Text(signal.kind.label)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white.opacity(0.7))
                                }

                                Text(signal.name)
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)

                                Text(signal.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        GlassCard {
                            VStack(spacing: 16) {
                                HStack {
                                    trendBadge
                                    Spacer()
                                    Text(signal.distanceLabel)
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                }

                                SignalStrengthBar(strength: signal.strength, trend: signal.trend)
                                    .frame(height: 10)

                                Text("\(signal.strengthPercent)% de proximité estimée")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Historique")
                                    .font(.headline)
                                    .foregroundStyle(.white)

                                SignalSparkline(history: signal.history, trend: signal.trend)
                                    .frame(height: 120)

                                Text("La courbe montre l'évolution du signal sur les dernières secondes. Monte = tu t'approches, descend = tu t'éloignes.")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Détail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }
                        .foregroundStyle(RadarTheme.accent)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var trendBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: signal.trend.icon)
            Text(signal.trend.label)
                .font(.subheadline.weight(.bold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RadarTheme.trendColor(signal.trend).opacity(0.15))
        .foregroundStyle(RadarTheme.trendColor(signal.trend))
        .clipShape(Capsule())
    }
}

struct SignalSparkline: View {
    let history: [SignalReading]
    let trend: ProximityTrend

    var body: some View {
        GeometryReader { geo in
            let points = normalizedPoints(in: geo.size)
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.04))

                if points.count >= 2 {
                    Path { path in
                        path.move(to: points[0])
                        for point in points.dropFirst() {
                            path.addLine(to: point)
                        }
                    }
                    .stroke(
                        LinearGradient(
                            colors: [RadarTheme.trendColor(trend).opacity(0.4), RadarTheme.trendColor(trend)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                    )

                    Path { path in
                        path.move(to: CGPoint(x: points[0].x, y: geo.size.height))
                        for point in points { path.addLine(to: point) }
                        path.addLine(to: CGPoint(x: points.last!.x, y: geo.size.height))
                        path.closeSubpath()
                    }
                    .fill(RadarTheme.trendColor(trend).opacity(0.12))
                } else {
                    Text("Pas assez de données")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.45))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }

    private func normalizedPoints(in size: CGSize) -> [CGPoint] {
        guard !history.isEmpty else { return [] }
        let values = history.map(\.value)
        let minV = values.min() ?? 0
        let maxV = values.max() ?? 100
        let range = max(maxV - minV, 1)

        return history.enumerated().map { index, reading in
            let x = size.width * CGFloat(index) / CGFloat(max(history.count - 1, 1))
            let y = size.height - (CGFloat((reading.value - minV) / range) * size.height * 0.85 + size.height * 0.075)
            return CGPoint(x: x, y: y)
        }
    }
}

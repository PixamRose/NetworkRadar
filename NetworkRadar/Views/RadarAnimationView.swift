import SwiftUI

struct RadarAnimationView: View {
    let signalCount: Int
    let isScanning: Bool

    @State private var rotation: Double = 0
    @State private var pulse = false

    var body: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { ring in
                Circle()
                    .stroke(RadarTheme.accent.opacity(0.12 - Double(ring) * 0.02), lineWidth: 1.5)
                    .frame(width: CGFloat(70 + ring * 44), height: CGFloat(70 + ring * 44))
            }

            Circle()
                .trim(from: 0, to: 0.28)
                .stroke(
                    AngularGradient(
                        colors: [RadarTheme.accent.opacity(0), RadarTheme.accent, RadarTheme.accentSecondary],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .frame(width: 210, height: 210)
                .rotationEffect(.degrees(rotation))

            ForEach(Array(blips.prefix(8).enumerated()), id: \.offset) { index, blip in
                Circle()
                    .fill(RadarTheme.trendColor(blip.trend))
                    .frame(width: blip.size, height: blip.size)
                    .shadow(color: RadarTheme.trendColor(blip.trend).opacity(0.8), radius: 6)
                    .offset(x: blip.x, y: blip.y)
                    .opacity(isScanning ? 1 : 0.35)
                    .animation(.easeInOut(duration: 0.8).delay(Double(index) * 0.05), value: blip.trend)
            }

            VStack(spacing: 4) {
                Text("\(signalCount)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("signaux")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
        .frame(height: 260)
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private var blips: [RadarBlip] {
        guard signalCount > 0 else {
            return (0..<3).map { i in
                RadarBlip(
                    x: cos(Double(i) * 2.1) * 40,
                    y: sin(Double(i) * 2.1) * 40,
                    size: 6,
                    trend: .unknown
                )
            }
        }

        return (0..<min(signalCount, 12)).map { index in
            let angle = Double(index) * (2 * .pi / Double(min(signalCount, 12)))
            let radius = 35 + Double(index % 4) * 18
            return RadarBlip(
                x: cos(angle) * radius,
                y: sin(angle) * radius,
                size: 7 + CGFloat(index % 3),
                trend: [.approaching, .stable, .receding, .unknown][index % 4]
            )
        }
    }
}

private struct RadarBlip {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let trend: ProximityTrend
}

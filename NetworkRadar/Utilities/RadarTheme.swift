import SwiftUI

enum RadarTheme {
    static let backgroundTop = Color(red: 0.02, green: 0.04, blue: 0.10)
    static let backgroundBottom = Color(red: 0.06, green: 0.10, blue: 0.22)
    static let accent = Color(red: 0.20, green: 0.85, blue: 1.0)
    static let accentSecondary = Color(red: 0.45, green: 0.35, blue: 1.0)
    static let cardFill = Color.white.opacity(0.06)
    static let cardStroke = Color.white.opacity(0.12)
    static let approach = Color(red: 0.25, green: 0.95, blue: 0.55)
    static let recede = Color(red: 1.0, green: 0.45, blue: 0.35)
    static let stable = Color(red: 0.55, green: 0.75, blue: 1.0)
    static let unknown = Color.white.opacity(0.45)

    static func trendColor(_ trend: ProximityTrend) -> Color {
        switch trend {
        case .approaching: return approach
        case .receding: return recede
        case .stable: return stable
        case .unknown: return unknown
        }
    }

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accent, accentSecondary],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

struct RadarBackground: View {
    var body: some View {
        ZStack {
            RadarTheme.backgroundGradient
            Circle()
                .fill(RadarTheme.accent.opacity(0.08))
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .offset(x: 120, y: -220)
            Circle()
                .fill(RadarTheme.accentSecondary.opacity(0.10))
                .frame(width: 260, height: 260)
                .blur(radius: 50)
                .offset(x: -140, y: 280)
        }
        .ignoresSafeArea()
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(RadarTheme.cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(RadarTheme.cardStroke, lineWidth: 1)
                    )
            )
    }
}

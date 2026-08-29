import SwiftUI

struct PermissionsView: View {
    @EnvironmentObject private var viewModel: RadarViewModel

    var body: some View {
        ZStack {
            RadarBackground()

            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 12) {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 52))
                            .foregroundStyle(RadarTheme.accentGradient)
                            .padding(.top, 40)

                        Text("Network Radar")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Repère les signaux autour de toi et vois en direct si tu t'approches ou t'éloignes.")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.65))
                            .padding(.horizontal, 12)
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            permissionRow(
                                icon: "dot.radiowaves.left.and.right",
                                title: "Bluetooth",
                                detail: "Scanne les appareils proches avec la force du signal (RSSI) pour calculer la proximité."
                            )
                            permissionRow(
                                icon: "location.fill",
                                title: "Localisation",
                                detail: "Nécessaire sur iOS pour afficher le nom du réseau Wi‑Fi connecté."
                            )
                            permissionRow(
                                icon: "network",
                                title: "Réseau local",
                                detail: "Découvre les appareils sur ton Wi‑Fi (imprimantes, TV, enceintes…)."
                            )
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Limitation iOS", systemImage: "info.circle.fill")
                                .font(.headline)
                                .foregroundStyle(RadarTheme.accent)
                            Text("Apple bloque le scan des réseaux Wi‑Fi voisins dans les apps tierces. Network Radar utilise le Bluetooth + la découverte LAN pour une expérience de proximité réelle.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        viewModel.requestPermissions()
                        viewModel.hasCompletedOnboarding = true
                    } label: {
                        Text("Activer le radar")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(RadarTheme.accentGradient)
                            .foregroundStyle(.black.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    Button("Continuer sans tout autoriser") {
                        viewModel.hasCompletedOnboarding = true
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.55))
                }
                .padding(24)
            }
        }
    }

    private func permissionRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(RadarTheme.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
    }
}

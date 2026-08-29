import SwiftUI

struct RadarScannerView: View {
    @EnvironmentObject private var viewModel: RadarViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                RadarBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        headerSection
                        radarSection
                        statsSection

                        if viewModel.showWiFiLimitationBanner {
                            wifiBanner
                        }

                        filtersSection
                        signalsSection
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .foregroundStyle(RadarTheme.accent)
                        Text("Network Radar")
                            .font(.headline)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.toggleScanning()
                    } label: {
                        Image(systemName: viewModel.isScanning ? "pause.circle.fill" : "play.circle.fill")
                            .font(.title2)
                            .foregroundStyle(RadarTheme.accent)
                    }
                }
            }
            .sheet(item: $viewModel.selectedSignal) { signal in
                SignalDetailSheet(signal: signal)
            }
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.isScanning ? "Scan actif" : "Scan en pause")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Text("Bouge lentement pour affiner la proximité")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
            Circle()
                .fill(viewModel.isScanning ? RadarTheme.approach : Color.orange)
                .frame(width: 10, height: 10)
                .overlay {
                    if viewModel.isScanning {
                        Circle()
                            .stroke(RadarTheme.approach.opacity(0.5), lineWidth: 4)
                            .scaleEffect(1.8)
                            .opacity(0.6)
                    }
                }
        }
        .padding(.top, 8)
    }

    private var radarSection: some View {
        GlassCard {
            RadarAnimationView(
                signalCount: viewModel.filteredSignals.count,
                isScanning: viewModel.isScanning
            )
            .frame(maxWidth: .infinity)
        }
    }

    private var statsSection: some View {
        HStack(spacing: 12) {
            statChip(title: "Signaux", value: "\(viewModel.filteredSignals.count)", color: RadarTheme.accent)
            statChip(title: "Approche", value: "\(viewModel.approachingCount)", color: RadarTheme.approach)
            statChip(title: "Éloignement", value: "\(viewModel.recedingCount)", color: RadarTheme.recede)
        }
    }

    private var wifiBanner: some View {
        GlassCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "wifi.exclamationmark")
                    .foregroundStyle(RadarTheme.accent)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Wi‑Fi voisins non disponibles")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                    Text("iOS n'autorise pas le scan des box/autres SSID. Utilise le mode Bluetooth ou LAN pour la proximité interactive.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Button {
                    withAnimation { viewModel.showWiFiLimitationBanner = false }
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
        }
    }

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Filtres")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.85))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ScanMode.allCases) { mode in
                        filterChip(
                            title: mode.title,
                            icon: mode.icon,
                            selected: viewModel.scanMode == mode
                        ) {
                            withAnimation(.spring(response: 0.35)) {
                                viewModel.scanMode = mode
                            }
                        }
                    }
                }
            }

            Picker("Tri", selection: $viewModel.sortMode) {
                ForEach(SignalSort.allCases) { sort in
                    Text(sort.title).tag(sort)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var signalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Signaux détectés")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.85))

            if viewModel.filteredSignals.isEmpty {
                GlassCard {
                    VStack(spacing: 10) {
                        Image(systemName: "wave.3.right")
                            .font(.largeTitle)
                            .foregroundStyle(RadarTheme.accent.opacity(0.7))
                        Text("Aucun signal pour l'instant")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Active le Bluetooth, connecte-toi au Wi‑Fi, ou approche-toi d'appareils électroniques.")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.filteredSignals) { signal in
                        SignalCardView(signal: signal) {
                            viewModel.selectedSignal = signal
                        }
                    }
                }
            }
        }
    }

    private func statChip(title: String, value: String, color: Color) -> some View {
        GlassCard {
            VStack(spacing: 4) {
                Text(value)
                    .font(.title3.bold())
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func filterChip(title: String, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.caption.weight(.bold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selected ? RadarTheme.accent.opacity(0.22) : Color.white.opacity(0.06))
            .foregroundStyle(selected ? RadarTheme.accent : .white.opacity(0.7))
            .overlay(
                Capsule()
                    .stroke(selected ? RadarTheme.accent.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

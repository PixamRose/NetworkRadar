import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: RadarViewModel

    var body: some View {
        Group {
            if viewModel.needsPermissions {
                PermissionsView()
            } else {
                RadarScannerView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.needsPermissions)
    }
}

#Preview {
    ContentView()
        .environmentObject(RadarViewModel())
}

import SwiftUI

@main
struct NetworkRadarApp: App {
    @StateObject private var viewModel = RadarViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}

import SwiftUI

@main
struct TripChecklistApp: App {
    @StateObject private var appCoordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appCoordinator)
                .preferredColorScheme(.dark)
        }
    }
}

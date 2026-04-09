import SwiftUI

struct RootView: View {
    @State private var showSplash = true

    var body: some View {
        Group {
            if showSplash {
                SplashView {
                    showSplash = false
                }
            } else {
                MainTabView()
            }
        }
    }
}

#if DEBUG
#Preview {
    RootView()
        .environmentObject(AppCoordinator())
}
#endif

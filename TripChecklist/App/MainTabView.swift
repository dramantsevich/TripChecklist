import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var app: AppCoordinator

    var body: some View {
        TabView {
            TripListView()
                .tabItem {
                    Label("Поездки", systemImage: "suitcase.fill")
                }

            TemplatesView()
                .tabItem {
                    Label("Шаблоны", systemImage: "square.grid.2x2.fill")
                }

            TripStatisticsView()
                .tabItem {
                    Label("Статистика", systemImage: "chart.pie.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Настройки", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color.accentColor)
        .onAppear {
            AppTheme.configureListAndFormChrome()
            AppTheme.configureNavigationBarForDarkContent()
        }
    }
}

#if DEBUG
#Preview {
    MainTabView()
        .environmentObject(AppCoordinator())
}
#endif

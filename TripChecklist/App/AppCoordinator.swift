import Combine
import SwiftUI

@MainActor
final class AppCoordinator: ObservableObject {
    let store: TripStore
    let tripList: TripListViewModel
    let templates: TemplatesViewModel
    let statistics: TripStatisticsViewModel
    let settings: SettingsViewModel

    private var cancellables = Set<AnyCancellable>()

    init() {
        let store = TripStore()
        self.store = store
        self.tripList = TripListViewModel(store: store)
        self.templates = TemplatesViewModel(store: store)
        self.statistics = TripStatisticsViewModel(store: store)
        self.settings = SettingsViewModel(store: store)

        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }
}

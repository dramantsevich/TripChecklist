import Combine
import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    private let store: TripStore
    private var cancellables = Set<AnyCancellable>()

    init(store: TripStore) {
        self.store = store
        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }

    var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    func resetAll() {
        store.resetAll()
    }
}

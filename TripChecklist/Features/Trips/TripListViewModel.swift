import Combine
import Foundation

@MainActor
final class TripListViewModel: ObservableObject {
    @Published var searchText: String = ""

    private let store: TripStore
    private var cancellables = Set<AnyCancellable>()

    init(store: TripStore) {
        self.store = store
        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }

    var isEmpty: Bool {
        store.trips.isEmpty
    }

    var filteredTrips: [Trip] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return store.trips }
        return store.trips.filter {
            $0.name.lowercased().contains(q) || $0.destination.lowercased().contains(q)
        }
    }

    func deleteTrip(id: UUID) {
        store.deleteTrip(id: id)
    }
}

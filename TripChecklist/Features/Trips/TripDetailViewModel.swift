import Combine
import Foundation

@MainActor
final class TripDetailViewModel: ObservableObject {
    let tripId: UUID

    private let store: TripStore
    private var cancellables = Set<AnyCancellable>()

    init(tripId: UUID, store: TripStore) {
        self.tripId = tripId
        self.store = store
        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }

    var trip: Trip? {
        store.trips.first { $0.id == tripId }
    }

    func togglePacked(itemId: UUID) {
        store.togglePacked(tripId: tripId, itemId: itemId)
    }

    func deleteItem(itemId: UUID) {
        store.deleteItem(tripId: tripId, itemId: itemId)
    }

    func markAllPacked(_ packed: Bool) {
        guard let idx = store.trips.firstIndex(where: { $0.id == tripId }) else { return }
        var t = store.trips[idx]
        for i in t.items.indices {
            t.items[i].isPacked = packed
        }
        t.updatedAt = Date()
        store.replaceTrip(t)
    }
}

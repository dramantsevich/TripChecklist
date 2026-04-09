import Combine
import Foundation

@MainActor
final class TemplatesViewModel: ObservableObject {
    @Published var selected: PackingTemplate?
    @Published var tripName: String = ""
    @Published var destination: String = ""

    private let store: TripStore
    private var cancellables = Set<AnyCancellable>()

    init(store: TripStore) {
        self.store = store
        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }

    func open(_ template: PackingTemplate) {
        selected = template
        tripName = template.name
        destination = ""
    }

    func createTrip(from template: PackingTemplate) {
        let trimmedName = tripName.trimmingCharacters(in: .whitespacesAndNewlines)
        let dest = destination.trimmingCharacters(in: .whitespacesAndNewlines)
        let trip = Trip(
            iconName: template.symbolName,
            name: trimmedName,
            destination: dest,
            items: template.makeItems()
        )
        store.addTrip(trip)
        selected = nil
    }

    func cancelSheet() {
        selected = nil
    }
}

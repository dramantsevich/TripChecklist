import Combine
import Foundation

@MainActor
final class TripStore: ObservableObject {
    @Published private(set) var trips: [Trip] = []

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let appDir = dir.appendingPathComponent("TripChecklist", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.fileURL = appDir.appendingPathComponent("v1_trips.json")
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else {
            trips = []
            return
        }
        let decoded = try? JSONDecoder().decode([Trip].self, from: data)
        trips = decoded ?? []
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(trips) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }

    func addTrip(_ trip: Trip) {
        var t = trip
        t.updatedAt = Date()
        trips.insert(t, at: 0)
        persist()
    }

    func replaceTrip(_ trip: Trip) {
        guard let idx = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        var t = trip
        t.updatedAt = Date()
        trips[idx] = t
        persist()
    }

    func deleteTrips(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            guard trips.indices.contains(index) else { continue }
            trips.remove(at: index)
        }
        persist()
    }

    func deleteTrip(id: UUID) {
        trips.removeAll { $0.id == id }
        persist()
    }

    func togglePacked(tripId: UUID, itemId: UUID) {
        guard let tIndex = trips.firstIndex(where: { $0.id == tripId }),
              let iIndex = trips[tIndex].items.firstIndex(where: { $0.id == itemId })
        else { return }
        var trip = trips[tIndex]
        trip.items[iIndex].isPacked.toggle()
        trip.updatedAt = Date()
        trips[tIndex] = trip
        persist()
    }

    func addItems(tripId: UUID, items: [ChecklistItem]) {
        guard let tIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        var trip = trips[tIndex]
        let base = trip.items.count
        for (i, var item) in items.enumerated() {
            item.sortIndex = base + i
            trip.items.append(item)
        }
        trip.updatedAt = Date()
        trips[tIndex] = trip
        persist()
    }

    func addItem(tripId: UUID, title: String, category: PackCategory) {
        guard let tIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        var trip = trips[tIndex]
        let next = trip.items.count
        let item = ChecklistItem(title: title, category: category, sortIndex: next)
        trip.items.append(item)
        trip.updatedAt = Date()
        trips[tIndex] = trip
        persist()
    }

    func deleteItem(tripId: UUID, itemId: UUID) {
        guard let tIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        var trip = trips[tIndex]
        trip.items.removeAll { $0.id == itemId }
        trip.updatedAt = Date()
        trips[tIndex] = trip
        persist()
    }

    func resetAll() {
        trips = []
        try? FileManager.default.removeItem(at: fileURL)
        persist()
    }

    var overallStats: (trips: Int, packed: Int, total: Int) {
        let total = trips.reduce(0) { $0 + $1.totalCount }
        let packed = trips.reduce(0) { $0 + $1.packedCount }
        return (trips.count, packed, total)
    }
}

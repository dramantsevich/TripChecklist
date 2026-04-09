import Combine
import Foundation

@MainActor
final class TripStatisticsViewModel: ObservableObject {
    private let store: TripStore
    private var cancellables = Set<AnyCancellable>()

    init(store: TripStore) {
        self.store = store
        store.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }

    var trips: [Trip] {
        store.trips
    }

    var isEmpty: Bool {
        store.trips.isEmpty
    }

    var overallStats: (trips: Int, packed: Int, total: Int) {
        store.overallStats
    }

    func categoryTotals() -> [PackCategory: (packed: Int, total: Int)] {
        var result: [PackCategory: (packed: Int, total: Int)] = [:]
        for cat in PackCategory.allCases {
            var packed = 0
            var total = 0
            for trip in store.trips {
                let items = trip.items.filter { $0.category == cat }
                total += items.count
                packed += items.filter(\.isPacked).count
            }
            result[cat] = (packed, total)
        }
        return result
    }

    func overallFraction(_ stats: (trips: Int, packed: Int, total: Int)) -> Double {
        guard stats.total > 0 else { return 0 }
        return Double(stats.packed) / Double(stats.total)
    }

    func percentText(_ stats: (trips: Int, packed: Int, total: Int)) -> String {
        guard stats.total > 0 else { return "0%" }
        let p = Int(round(Double(stats.packed) / Double(stats.total) * 100))
        return "\(p)%"
    }

    var categoriesAreAllEmpty: Bool {
        categoryTotals().values.allSatisfy { $0.total == 0 }
    }
}

import Foundation

enum PackCategory: String, CaseIterable, Codable, Identifiable {
    case documents
    case clothes
    case electronics
    case toiletries
    case health
    case accessories

    var id: String { rawValue }

    var title: String {
        switch self {
        case .documents: return "Документы"
        case .clothes: return "Одежда"
        case .electronics: return "Техника"
        case .toiletries: return "Гигиена"
        case .health: return "Аптечка"
        case .accessories: return "Другое"
        }
    }

    var symbolName: String {
        switch self {
        case .documents: return "doc.text.fill"
        case .clothes: return "tshirt.fill"
        case .electronics: return "cable.connector"
        case .toiletries: return "shower.fill"
        case .health: return "cross.case.fill"
        case .accessories: return "backpack.fill"
        }
    }
}

struct ChecklistItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var isPacked: Bool
    var category: PackCategory
    var sortIndex: Int

    init(
        id: UUID = UUID(),
        title: String,
        isPacked: Bool = false,
        category: PackCategory,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.title = title
        self.isPacked = isPacked
        self.category = category
        self.sortIndex = sortIndex
    }
}

struct Trip: Identifiable, Codable, Equatable {
    var iconName: String?
    var id: UUID
    var name: String
    var destination: String
    var dateStart: Date?
    var dateEnd: Date?
    var notes: String
    var items: [ChecklistItem]
    var createdAt: Date
    var updatedAt: Date

    var packedCount: Int { items.filter(\.isPacked).count }
    var totalCount: Int { items.count }

    var completionFraction: Double {
        guard totalCount > 0 else { return 0 }
        return Double(packedCount) / Double(totalCount)
    }

    var listIconSystemName: String {
        let t = iconName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if t.isEmpty { return Self.defaultListIconName }
        return t
    }

    static let defaultListIconName = "airplane.departure"

    init(
        id: UUID = UUID(),
        iconName: String? = nil,
        name: String,
        destination: String,
        dateStart: Date? = nil,
        dateEnd: Date? = nil,
        notes: String = "",
        items: [ChecklistItem] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.iconName = iconName
        self.id = id
        self.name = name
        self.destination = destination
        self.dateStart = dateStart
        self.dateEnd = dateEnd
        self.notes = notes
        self.items = items
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct TripListIconChoice: Identifiable, Hashable {
    var id: String { systemName }
    let systemName: String
    let title: String
}

enum TripListIconLibrary {
    static let all: [TripListIconChoice] = [
        TripListIconChoice(systemName: "airplane.departure", title: "Самолёт"),
        TripListIconChoice(systemName: "suitcase.cart.fill", title: "Чемодан"),
        TripListIconChoice(systemName: "beach.umbrella.fill", title: "Пляж"),
        TripListIconChoice(systemName: "building.2.fill", title: "Город"),
        TripListIconChoice(systemName: "figure.hiking", title: "Треккинг"),
        TripListIconChoice(systemName: "briefcase.fill", title: "Командировка"),
        TripListIconChoice(systemName: "car.fill", title: "Авто"),
        TripListIconChoice(systemName: "bus.fill", title: "Автобус"),
        TripListIconChoice(systemName: "tram.fill", title: "Трамвай"),
        TripListIconChoice(systemName: "ticket.fill", title: "Билеты"),
        TripListIconChoice(systemName: "sailboat.fill", title: "Яхта"),
        TripListIconChoice(systemName: "ferry.fill", title: "Паром"),
        TripListIconChoice(systemName: "bicycle", title: "Вело"),
        TripListIconChoice(systemName: "map.fill", title: "Карта"),
        TripListIconChoice(systemName: "mappin.circle.fill", title: "Точка"),
        TripListIconChoice(systemName: "globe.americas.fill", title: "Мир"),
        TripListIconChoice(systemName: "tent.fill", title: "Кемпинг"),
        TripListIconChoice(systemName: "camera.fill", title: "Фото"),
        TripListIconChoice(systemName: "backpack.fill", title: "Рюкзак"),
        TripListIconChoice(systemName: "heart.fill", title: "Отдых"),
        TripListIconChoice(systemName: "sun.max.fill", title: "Солнце"),
        TripListIconChoice(systemName: "snowflake", title: "Снег"),
    ]
}

struct PackingTemplate: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let symbolName: String
    let rows: [(title: String, category: PackCategory)]

    func makeItems() -> [ChecklistItem] {
        rows.enumerated().map { index, row in
            ChecklistItem(title: row.title, category: row.category, sortIndex: index)
        }
    }
}

enum PackingTemplateLibrary {
    static let all: [PackingTemplate] = [
        PackingTemplate(
            id: "city",
            name: "Городской уикенд",
            subtitle: "Короткая поездка на 2–3 дня",
            symbolName: "building.2.fill",
            rows: [
                ("Паспорт / права", .documents),
                ("Банковские карты", .documents),
                ("Телефон + зарядка", .electronics),
                ("Наушники", .electronics),
                ("Сменная одежда", .clothes),
                ("Удобная обувь", .clothes),
                ("Зубная щётка", .toiletries),
                ("Дезодорант", .toiletries),
                ("Лекарства по назначению", .health),
                ("Зонт / ветровка", .accessories),
            ]
        ),
        PackingTemplate(
            id: "beach",
            name: "Пляж и море",
            subtitle: "Солнце, вода и отдых",
            symbolName: "beach.umbrella.fill",
            rows: [
                ("Загранпаспорт", .documents),
                ("Страховка", .documents),
                ("Купальник / плавки", .clothes),
                ("Солнцезащитный крем", .toiletries),
                ("Полотенце", .accessories),
                ("Сандалии", .clothes),
                ("Пауэрбанк", .electronics),
                ("Влажные салфетки", .toiletries),
                ("Вода и перекус", .health),
            ]
        ),
        PackingTemplate(
            id: "hike",
            name: "Треккинг",
            subtitle: "Активный отдых на природе",
            symbolName: "figure.hiking",
            rows: [
                ("Карта / офлайн-maps", .electronics),
                ("Треккинговая обувь", .clothes),
                ("Термобельё", .clothes),
                ("Рюкзак", .accessories),
                ("Фонарик", .accessories),
                ("Аптечка", .health),
                ("Вода", .health),
                ("Перекус", .health),
                ("Дождевик", .clothes),
                ("Пауэрбанк + кабель", .electronics),
            ]
        ),
        PackingTemplate(
            id: "business",
            name: "Командировка",
            subtitle: "Работа и встречи",
            symbolName: "briefcase.fill",
            rows: [
                ("Паспорт", .documents),
                ("Билеты / посадочные", .documents),
                ("Ноутбук + зарядка", .electronics),
                ("Адаптер питания", .electronics),
                ("Деловой костюм", .clothes),
                ("Рубашки / блузки", .clothes),
                ("Визитки", .documents),
                ("Гигиенический набор", .toiletries),
                ("Личные лекарства", .health),
            ]
        ),
    ]
}

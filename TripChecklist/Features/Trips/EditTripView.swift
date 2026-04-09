import SwiftUI

struct EditTripView: View {
    enum Mode {
        case create
        case edit(UUID)
    }

    let mode: Mode

    @EnvironmentObject private var app: AppCoordinator
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var destination: String = ""
    @State private var dateStart: Date = Date()
    @State private var dateEnd: Date = Date().addingTimeInterval(86_400 * 2)
    @State private var hasStartDate: Bool = false
    @State private var hasEndDate: Bool = false
    @State private var notes: String = ""
    @State private var listIconSystemName: String = Trip.defaultListIconName

    private let listIconColumns = [
        GridItem(.adaptive(minimum: 52, maximum: 56), spacing: 10),
    ]

    private var store: TripStore {
        app.store
    }

    var body: some View {
        Form {
            Section(header: Text("Поездка")) {
                TextField("Название", text: $name)
                TextField("Направление (город, страна)", text: $destination)
            }

            Section(
                header: Text("Иконка в списке"),
                footer: Text("Только системные SF Symbols — как в требованиях к проекту (без своих картинок).")
            ) {
                LazyVGrid(columns: listIconColumns, spacing: 10) {
                    ForEach(TripListIconLibrary.all) { choice in
                        Button {
                            listIconSystemName = choice.systemName
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(UIColor.secondarySystemGroupedBackground))
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(
                                        listIconSystemName == choice.systemName
                                            ? Color.accentColor
                                            : Color(UIColor.separator),
                                        lineWidth: listIconSystemName == choice.systemName ? 2 : 0.5
                                    )
                                Image(systemName: choice.systemName)
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundColor(Color.accentColor)
                                    .symbolRenderingMode(.monochrome)
                            }
                            .frame(height: 52)
                            .accessibilityLabel(choice.title)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(header: Text("Даты")) {
                Toggle("Начало поездки", isOn: $hasStartDate)
                if hasStartDate {
                    DatePicker("Дата начала", selection: $dateStart, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }

                Toggle("Окончание", isOn: $hasEndDate)
                if hasEndDate {
                    DatePicker("Дата окончания", selection: $dateEnd, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
            }

            Section(header: Text("Заметки")) {
                ZStack(alignment: .topLeading) {
                    if notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Напоминания, отель, контакты…")
                            .foregroundColor(Color(UIColor.secondaryLabel))
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $notes)
                        .frame(minHeight: 110)
                }
            }
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Закрыть") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Сохранить") { save() }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear(perform: load)
    }

    private var title: String {
        switch mode {
        case .create: return "Новая поездка"
        case .edit: return "Редактирование"
        }
    }

    private func load() {
        switch mode {
        case .create:
            name = ""
            destination = ""
            notes = ""
            hasStartDate = false
            hasEndDate = false
            listIconSystemName = Trip.defaultListIconName
        case let .edit(id):
            guard let trip = store.trips.first(where: { $0.id == id }) else { return }
            name = trip.name
            destination = trip.destination
            notes = trip.notes
            listIconSystemName = trip.listIconSystemName
            hasStartDate = trip.dateStart != nil
            hasEndDate = trip.dateEnd != nil
            if let s = trip.dateStart { dateStart = s }
            if let e = trip.dateEnd { dateEnd = e }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDest = destination.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .create:
            let trip = Trip(
                iconName: listIconSystemName,
                name: trimmedName,
                destination: trimmedDest,
                dateStart: hasStartDate ? startOfDay(dateStart) : nil,
                dateEnd: hasEndDate ? startOfDay(max(dateEnd, dateStart)) : nil,
                notes: notes
            )
            store.addTrip(trip)
        case let .edit(id):
            guard var existing = store.trips.first(where: { $0.id == id }) else { return }
            existing.iconName = listIconSystemName
            existing.name = trimmedName
            existing.destination = trimmedDest
            let start = hasStartDate ? startOfDay(dateStart) : nil
            let endDay = hasEndDate ? startOfDay(max(dateEnd, dateStart)) : nil
            existing.dateStart = start
            existing.dateEnd = endDay
            existing.notes = notes
            store.replaceTrip(existing)
        }

        dismiss()
    }

    private func startOfDay(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }
}

#if DEBUG
#Preview {
    NavigationView {
        EditTripView(mode: .create)
    }
    .environmentObject(AppCoordinator())
}
#endif

import SwiftUI

struct AddChecklistItemView: View {
    let tripId: UUID

    @EnvironmentObject private var app: AppCoordinator
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var category: PackCategory = .accessories

    private var store: TripStore {
        app.store
    }

    var body: some View {
        Form {
            Section(header: Text("Вещь")) {
                TextField("Название", text: $title)
                Picker("Категория", selection: $category) {
                    ForEach(PackCategory.allCases) { cat in
                        HStack {
                            Image(systemName: cat.symbolName)
                            Text(cat.title)
                        }
                        .tag(cat)
                    }
                }
            }
        }
        .navigationTitle("Новый пункт")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Отмена") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Добавить") {
                    let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !t.isEmpty else { return }
                    store.addItem(tripId: tripId, title: t, category: category)
                    dismiss()
                }
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationView {
        AddChecklistItemView(tripId: UUID())
    }
    .environmentObject(AppCoordinator())
}
#endif

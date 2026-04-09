import SwiftUI

struct TripDetailView: View {
    @StateObject private var viewModel: TripDetailViewModel
    @EnvironmentObject private var app: AppCoordinator

    @State private var showEdit = false
    @State private var showAddItem = false

    init(tripId: UUID, store: TripStore) {
        _viewModel = StateObject(wrappedValue: TripDetailViewModel(tripId: tripId, store: store))
    }

    var body: some View {
        Group {
            if let trip = viewModel.trip {
                content(for: trip)
            } else {
                Text("Поездка не найдена")
                    .foregroundColor(AppTheme.secondaryText)
                    .padding()
            }
        }
    }

    @ViewBuilder
    private func content(for trip: Trip) -> some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerCard(trip: trip)

                    quickActions(for: trip)

                    ForEach(PackCategory.allCases) { category in
                        let items = trip.items
                            .filter { $0.category == category }
                            .sorted { $0.sortIndex < $1.sortIndex }

                        if !items.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: category.symbolName)
                                        .foregroundColor(Color.accentColor)
                                    Text(category.title)
                                        .font(AppTheme.captionFont().weight(.semibold))
                                        .foregroundColor(AppTheme.tertiaryText)
                                }
                                .padding(.horizontal, 4)

                                ForEach(items) { item in
                                    itemRow(item: item)
                                }
                            }
                        }
                    }

                    if trip.items.isEmpty {
                        Text("Добавьте вещи вручную или примените шаблон на вкладке «Шаблоны».")
                            .font(AppTheme.captionFont())
                            .foregroundColor(AppTheme.secondaryText)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(detailCardBackground)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        showAddItem = true
                    } label: {
                        Label("Добавить вещь", systemImage: "plus")
                    }

                    Button {
                        showEdit = true
                    } label: {
                        Label("Изменить поездку", systemImage: "pencil")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                }
                .accessibilityLabel("Действия")
            }
        }
        .sheet(isPresented: $showEdit) {
            NavigationView {
                EditTripView(mode: .edit(trip.id))
            }
            .navigationViewStyle(.stack)
            .environmentObject(app)
        }
        .sheet(isPresented: $showAddItem) {
            NavigationView {
                AddChecklistItemView(tripId: trip.id)
            }
            .navigationViewStyle(.stack)
            .environmentObject(app)
        }
    }

    private var detailCardBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
            .fill(AppTheme.cardFill)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
    }

    private func headerCard(trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.destination.isEmpty ? "Направление не указано" : trip.destination)
                        .font(AppTheme.titleFont())
                        .foregroundColor(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)

                    Text(dateRangeText(trip))
                        .font(AppTheme.captionFont())
                        .foregroundColor(AppTheme.secondaryText)
                }
                Spacer(minLength: 8)
                Text("\(trip.packedCount)/\(trip.totalCount)")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundColor(.white)
                    .layoutPriority(1)
            }

            ProgressView(value: trip.completionFraction)
                .tint(Color.accentColor)

            if !trip.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(trip.notes)
                    .font(AppTheme.bodyFont())
                    .foregroundColor(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                .fill(AppTheme.cardFill)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                        .stroke(AppTheme.cardStroke, lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func quickActions(for trip: Trip) -> some View {
        VStack(spacing: 10) {
            Button {
                showAddItem = true
            } label: {
                Label("Добавить вещь", systemImage: "plus")
                    .font(AppTheme.captionFont().weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.accentColor)

            if trip.totalCount > 0 {
                Button {
                    viewModel.markAllPacked(true)
                } label: {
                    Label("Всё собрано", systemImage: "checkmark.circle")
                        .font(AppTheme.captionFont().weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
        }
        .padding(.vertical, 4)
    }

    private func itemRow(item: ChecklistItem) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                viewModel.togglePacked(itemId: item.id)
            } label: {
                Image(systemName: item.isPacked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(item.isPacked ? Color.accentColor : Color.white.opacity(0.35))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(AppTheme.bodyFont())
                    .foregroundColor(.white)
                    .strikethrough(item.isPacked, color: .white.opacity(0.35))
                    .lineLimit(3)
                    .minimumScaleFactor(0.9)

                Text(item.category.title)
                    .font(.caption)
                    .foregroundColor(AppTheme.tertiaryText)
            }

            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(detailCardBackground)
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.togglePacked(itemId: item.id)
        }
        .contextMenu {
            Button(role: .destructive) {
                viewModel.deleteItem(itemId: item.id)
            } label: {
                Label("Удалить", systemImage: "trash")
            }
        }
    }

    private func dateRangeText(_ trip: Trip) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .medium

        switch (trip.dateStart, trip.dateEnd) {
        case let (s?, e?):
            return "\(formatter.string(from: s)) — \(formatter.string(from: e))"
        case let (s?, nil):
            return "С \(formatter.string(from: s))"
        case let (nil, e?):
            return "До \(formatter.string(from: e))"
        case (nil, nil):
            return "Даты не заданы"
        }
    }
}

#if DEBUG
private struct TripDetailPreviewHost: View {
    @StateObject private var app = AppCoordinator()

    var body: some View {
        NavigationView {
            TripDetailView(tripId: UUID(), store: app.store)
        }
        .environmentObject(app)
    }
}

#Preview {
    TripDetailPreviewHost()
}
#endif

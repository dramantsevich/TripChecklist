import SwiftUI

struct TripListView: View {
    @EnvironmentObject private var app: AppCoordinator

    var body: some View {
        TripListViewBody(tripList: app.tripList)
            .environmentObject(app)
    }
}

private struct TripListViewBody: View {
    @ObservedObject var tripList: TripListViewModel
    @EnvironmentObject private var app: AppCoordinator
    @State private var showNewTrip = false

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient.ignoresSafeArea()

                if app.store.trips.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 14) {
                            Text("Активные списки")
                                .font(AppTheme.captionFont().weight(.semibold))
                                .foregroundColor(AppTheme.tertiaryText)
                                .padding(.horizontal, 4)

                            if tripList.filteredTrips.isEmpty {
                                Text("Ничего не найдено. Измените запрос или сбросьте поиск.")
                                    .font(AppTheme.bodyFont())
                                    .foregroundColor(AppTheme.secondaryText)
                                    .multilineTextAlignment(.leading)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(tripCardChrome)
                            } else {
                                ForEach(tripList.filteredTrips) { trip in
                                    NavigationLink(
                                        destination: TripDetailView(tripId: trip.id, store: app.store)
                                    ) {
                                        TripRowView(trip: trip)
                                    }
                                    .buttonStyle(.plain)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            tripList.deleteTrip(id: trip.id)
                                        } label: {
                                            Label("Удалить поездку", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                }
            }
            .navigationTitle("Мои поездки")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $tripList.searchText, prompt: "Поиск по названию или городу")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        tripList.searchText = ""
                        showNewTrip = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .accessibilityLabel("Новая поездка")
                }
            }
            .sheet(isPresented: $showNewTrip) {
                NavigationView {
                    EditTripView(mode: .create)
                }
                .navigationViewStyle(.stack)
                .environmentObject(app)
            }
        }
        .navigationViewStyle(.stack)
    }

    private var tripCardChrome: some View {
        RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
            .fill(AppTheme.cardFill)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "map.fill")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .imageScale(.large)
                    .padding(.bottom, 4)
                    .accessibilityHidden(true)

                Text("Пока нет поездок")
                    .font(AppTheme.titleFont())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text("Создайте первую поездку или начните с готового шаблона во вкладке «Шаблоны».")
                    .font(AppTheme.bodyFont())
                    .foregroundColor(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                Button {
                    tripList.searchText = ""
                    showNewTrip = true
                } label: {
                    Label("Новая поездка", systemImage: "plus")
                        .font(AppTheme.headlineFont())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.accentColor)
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct TripRowView: View {
    let trip: Trip

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.accentColor.opacity(0.22))
                    .frame(width: 44, height: 44)
                Image(systemName: trip.listIconSystemName)
                    .font(.system(size: 20, weight: .semibold))
                    .symbolRenderingMode(.monochrome)
                    .foregroundColor(Color.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(trip.name)
                    .font(AppTheme.headlineFont())
                    .foregroundColor(.white)

                Text(trip.destination.isEmpty ? "Без направления" : trip.destination)
                    .font(AppTheme.captionFont())
                    .foregroundColor(AppTheme.secondaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)

                ProgressView(value: trip.completionFraction)
                    .tint(Color.accentColor)
                    .padding(.top, 4)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.35))
                .padding(.top, 4)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                .fill(AppTheme.cardFill)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                        .stroke(AppTheme.cardStroke, lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
    }
}

#if DEBUG
#Preview {
    TripListView()
        .environmentObject(AppCoordinator())
}
#endif

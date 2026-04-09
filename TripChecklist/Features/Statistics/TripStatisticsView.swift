import SwiftUI

struct TripStatisticsView: View {
    @EnvironmentObject private var app: AppCoordinator

    private var viewModel: TripStatisticsViewModel {
        app.statistics
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        summaryCard

                        if viewModel.isEmpty {
                            Text("Создайте поездку, чтобы видеть прогресс по всем спискам.")
                                .font(AppTheme.bodyFont())
                                .foregroundColor(AppTheme.secondaryText)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 18)
                                .padding(.top, 8)
                        } else {
                            ForEach(viewModel.trips) { trip in
                                tripCard(trip)
                            }
                        }

                        categoryCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Статистика")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(.stack)
    }

    private var summaryCard: some View {
        let stats = viewModel.overallStats

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.doc.horizontal.fill")
                    .foregroundColor(Color.accentColor)
                    .font(.system(size: 22, weight: .semibold))
                Text("Общий прогресс")
                    .font(AppTheme.titleFont())
                    .foregroundColor(.white)
            }

            VStack(spacing: 10) {
                statPill(title: "Поездок", value: "\(stats.trips)")
                statPill(title: "Собрано", value: "\(stats.packed)")
                statPill(title: "Всего", value: "\(stats.total)")
            }

            ProgressView(value: viewModel.overallFraction(stats))
                .tint(Color.accentColor)

            Text("\(viewModel.percentText(stats)) вещей отмечено как собранные.")
                .font(AppTheme.captionFont())
                .foregroundColor(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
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
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundColor(.white)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(.caption)
                .foregroundColor(AppTheme.tertiaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
    }

    private func tripCard(_ trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: trip.listIconSystemName)
                    .font(.system(size: 20, weight: .semibold))
                    .symbolRenderingMode(.monochrome)
                    .foregroundColor(Color.accentColor)
                    .frame(width: 28, alignment: .center)
                Text(trip.name)
                    .font(AppTheme.headlineFont())
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                Spacer(minLength: 8)
                Text("\(trip.packedCount)/\(trip.totalCount)")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundColor(AppTheme.secondaryText)
                    .layoutPriority(1)
            }

            ProgressView(value: trip.completionFraction)
                .tint(Color.accentColor)

            Text(trip.destination.isEmpty ? "Направление не указано" : trip.destination)
                .font(.caption)
                .foregroundColor(AppTheme.tertiaryText)
                .lineLimit(2)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                        .stroke(AppTheme.cardStroke, lineWidth: 1)
                )
        )
    }

    private var categoryCard: some View {
        let counts = viewModel.categoryTotals()

        return VStack(alignment: .leading, spacing: 12) {
            Text("По категориям")
                .font(AppTheme.titleFont())
                .foregroundColor(.white)

            if viewModel.categoriesAreAllEmpty {
                Text("Категории появятся, когда в списках появятся вещи.")
                    .font(AppTheme.captionFont())
                    .foregroundColor(AppTheme.secondaryText)
            } else {
                ForEach(PackCategory.allCases) { cat in
                    let pair = counts[cat] ?? (packed: 0, total: 0)
                    if pair.total > 0 {
                        categoryRow(cat: cat, pair: pair)
                    }
                }
            }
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
    }

    private func categoryRow(cat: PackCategory, pair: (packed: Int, total: Int)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Label {
                    Text(cat.title)
                        .font(AppTheme.bodyFont())
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                } icon: {
                    Image(systemName: cat.symbolName)
                }
                .labelStyle(.titleAndIcon)
                .foregroundColor(.white)

                Spacer(minLength: 8)

                Text("\(pair.packed)/\(pair.total)")
                    .foregroundColor(AppTheme.secondaryText)
                    .font(.caption.weight(.semibold))
                    .layoutPriority(1)
            }

            ProgressView(value: pair.total == 0 ? 0 : Double(pair.packed) / Double(pair.total))
                .tint(Color.accentColor)
        }
    }
}

#if DEBUG
#Preview {
    TripStatisticsView()
        .environmentObject(AppCoordinator())
}
#endif

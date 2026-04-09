import SwiftUI

struct TemplatesView: View {
    @EnvironmentObject private var app: AppCoordinator

    var body: some View {
        TemplatesViewBody(viewModel: app.templates)
            .environmentObject(app)
    }
}

private struct TemplatesViewBody: View {
    @ObservedObject var viewModel: TemplatesViewModel

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 14) {
                        Text("Выберите шаблон — мы подставим готовый список. Название и город можно изменить перед сохранением.")
                            .font(AppTheme.captionFont())
                            .foregroundColor(AppTheme.secondaryText)
                            .padding(.horizontal, 4)
                            .padding(.bottom, 4)
                            .fixedSize(horizontal: false, vertical: true)

                        ForEach(PackingTemplateLibrary.all) { template in
                            Button {
                                viewModel.open(template)
                            } label: {
                                templateCard(template)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Шаблоны")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $viewModel.selected) { template in
                NavigationView {
                    Form {
                        Section(header: Text("Поездка")) {
                            TextField("Название", text: $viewModel.tripName)
                            TextField("Направление", text: $viewModel.destination)
                        }

                        Section(header: Text("Что добавим")) {
                            Text(template.subtitle)
                                .font(AppTheme.captionFont())
                                .foregroundColor(.secondary)

                            Text("Пунктов: \(template.rows.count)")
                                .font(AppTheme.captionFont())
                                .foregroundColor(.secondary)
                        }
                    }
                    .navigationTitle(template.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Закрыть") {
                                viewModel.cancelSheet()
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Создать") {
                                viewModel.createTrip(from: template)
                            }
                            .disabled(viewModel.tripName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
                .navigationViewStyle(.stack)
            }
        }
        .navigationViewStyle(.stack)
    }

    private func templateCard(_ template: PackingTemplate) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 52, height: 52)
                Image(systemName: template.symbolName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(Color.accentColor)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(template.name)
                    .font(AppTheme.titleFont())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)

                Text(template.subtitle)
                    .font(AppTheme.captionFont())
                    .foregroundColor(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Image(systemName: "list.bullet")
                    Text("\(template.rows.count) пунктов")
                }
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.tertiaryText)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.35))
                .padding(.top, 6)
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
}

#if DEBUG
#Preview {
    TemplatesView()
        .environmentObject(AppCoordinator())
}
#endif

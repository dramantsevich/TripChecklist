import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var app: AppCoordinator
    @State private var confirmReset = false

    private var viewModel: SettingsViewModel {
        app.settings
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        settingsBlock(
                            title: "О приложении",
                            content: {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("Версия")
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text(viewModel.appVersion)
                                            .foregroundColor(AppTheme.secondaryText)
                                    }
                                    .font(AppTheme.bodyFont())

                                    Text("Утилита для списков вещей в поездку: шаблоны, категории и прогресс на устройстве без аккаунтов.")
                                        .font(AppTheme.captionFont())
                                        .foregroundColor(AppTheme.secondaryText)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        )

                        settingsBlock(
                            title: "Конфиденциальность",
                            content: {
                                Text("Данные хранятся только на этом устройстве и не передаются разработчику. Вы можете очистить всё одной кнопкой ниже.")
                                    .font(AppTheme.captionFont())
                                    .foregroundColor(AppTheme.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        )

                        settingsBlock(
                            title: "Данные",
                            content: {
                                Button(role: .destructive) {
                                    confirmReset = true
                                } label: {
                                    Label("Удалить все поездки", systemImage: "trash")
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
            .alert("Удалить все данные?", isPresented: $confirmReset) {
                Button("Отмена", role: .cancel) {}
                Button("Удалить", role: .destructive) {
                    viewModel.resetAll()
                }
            } message: {
                Text("Это действие нельзя отменить. Списки будут удалены с устройства.")
            }
        }
        .navigationViewStyle(.stack)
    }

    private func settingsBlock<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(AppTheme.captionFont().weight(.semibold))
                .foregroundColor(AppTheme.tertiaryText)

            content()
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
    }
}

#if DEBUG
#Preview {
    SettingsView()
        .environmentObject(AppCoordinator())
}
#endif

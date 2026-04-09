import SwiftUI
import UIKit

enum AppTheme {
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.11, blue: 0.14),
            Color(red: 0.07, green: 0.35, blue: 0.42),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardFill = Color.white.opacity(0.11)
    static let cardStroke = Color.white.opacity(0.22)
    static let secondaryText = Color.white.opacity(0.75)
    static let tertiaryText = Color.white.opacity(0.55)

    static let cornerRadius: CGFloat = 16

    static func titleFont() -> Font {
        .system(.title2, design: .rounded).weight(.semibold)
    }

    static func headlineFont() -> Font {
        .system(.headline, design: .rounded)
    }

    static func bodyFont() -> Font {
        .system(.body, design: .rounded)
    }

    static func captionFont() -> Font {
        .system(.subheadline, design: .rounded)
    }

    static func splashLogoSize(for side: CGFloat) -> CGFloat {
        min(max(side * 0.13, 40), 58)
    }

    static func splashRingSize(for side: CGFloat) -> CGFloat {
        min(max(side * 0.36, 108), 148)
    }

    static func configureListAndFormChrome() {
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = .clear
    }

    static func configureNavigationBarForDarkContent() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]

        let nav = UINavigationBar.appearance()
        nav.standardAppearance = appearance
        nav.compactAppearance = appearance
        nav.scrollEdgeAppearance = appearance
        nav.compactScrollEdgeAppearance = appearance
        nav.tintColor = UIColor(Color.accentColor)
    }
}

struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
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

extension View {
    func glassCard() -> some View {
        modifier(GlassCard())
    }
}

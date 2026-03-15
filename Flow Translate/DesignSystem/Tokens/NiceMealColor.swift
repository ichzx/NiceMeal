import SwiftUI
import UIKit

enum NiceMealColor {
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let surfacePrimary = Color(uiColor: .secondarySystemGroupedBackground)
    static let surfaceSecondary = Color(uiColor: .tertiarySystemGroupedBackground)
    static let elevated = Color(uiColor: .systemBackground)
    static let strokeSubtle = Color(uiColor: .separator.withAlphaComponent(0.12))
    static let strokeStrong = Color(uiColor: .separator.withAlphaComponent(0.28))

    static let accent = Color.dynamic(
        light: UIColor(red: 0.18, green: 0.53, blue: 0.39, alpha: 1),
        dark: UIColor(red: 0.33, green: 0.77, blue: 0.57, alpha: 1)
    )
    static let onAccent = Color.dynamic(
        light: .white,
        dark: UIColor(red: 0.05, green: 0.15, blue: 0.10, alpha: 1)
    )
    static let accentSoft = Color.dynamic(
        light: UIColor(red: 0.90, green: 0.96, blue: 0.92, alpha: 1),
        dark: UIColor(red: 0.14, green: 0.24, blue: 0.19, alpha: 1)
    )
    static let accentSurface = accentSoft
    static let accentBorder = Color.dynamic(
        light: UIColor(red: 0.60, green: 0.79, blue: 0.69, alpha: 1),
        dark: UIColor(red: 0.32, green: 0.54, blue: 0.43, alpha: 1)
    )

    static let macroCarbs = Color.dynamic(
        light: UIColor(red: 0.82, green: 0.60, blue: 0.12, alpha: 1),
        dark: UIColor(red: 0.91, green: 0.74, blue: 0.30, alpha: 1)
    )
    static let macroFat = Color.dynamic(
        light: UIColor(red: 0.79, green: 0.34, blue: 0.45, alpha: 1),
        dark: UIColor(red: 0.92, green: 0.55, blue: 0.64, alpha: 1)
    )
    static let macroProtein = Color.dynamic(
        light: UIColor(red: 0.18, green: 0.53, blue: 0.86, alpha: 1),
        dark: UIColor(red: 0.45, green: 0.72, blue: 0.98, alpha: 1)
    )
}

private extension Color {
    static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? dark : light
            }
        )
    }
}

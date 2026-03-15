import SwiftUI
import UIKit

enum NiceMealColor {
    static let canvas = Color.dynamic(
        light: UIColor(red: 0.965, green: 0.977, blue: 0.968, alpha: 1),
        dark: UIColor(red: 0.10, green: 0.12, blue: 0.11, alpha: 1)
    )
    static let surfacePrimary = Color.dynamic(
        light: UIColor(red: 0.978, green: 0.988, blue: 0.980, alpha: 1),
        dark: UIColor(red: 0.14, green: 0.16, blue: 0.15, alpha: 1)
    )
    static let surfaceSecondary = Color.dynamic(
        light: UIColor(red: 0.953, green: 0.967, blue: 0.956, alpha: 1),
        dark: UIColor(red: 0.12, green: 0.14, blue: 0.13, alpha: 1)
    )
    static let elevated = Color.dynamic(
        light: UIColor(red: 0.992, green: 0.997, blue: 0.993, alpha: 1),
        dark: UIColor(red: 0.17, green: 0.19, blue: 0.18, alpha: 1)
    )
    static let strokeSubtle = Color.dynamic(
        light: UIColor(red: 0.55, green: 0.62, blue: 0.57, alpha: 0.12),
        dark: UIColor(red: 0.44, green: 0.51, blue: 0.47, alpha: 0.30)
    )
    static let strokeStrong = Color.dynamic(
        light: UIColor(red: 0.48, green: 0.56, blue: 0.51, alpha: 0.20),
        dark: UIColor(red: 0.53, green: 0.61, blue: 0.57, alpha: 0.40)
    )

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

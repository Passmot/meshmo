import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Forest and apricot palette, matching the Android overlay.
enum BrandTheme {
    // Stand-ins for the system colors upstream views use directly.
    static let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    static let rust = Color(red: 156/255, green: 79/255, blue: 29/255)
    static let apricot = Color(red: 243/255, green: 164/255, blue: 107/255)
    static let muted = Color(red: 83/255, green: 99/255, blue: 87/255)
    static let danger = Color(red: 179/255, green: 38/255, blue: 30/255)

    static func palette(_ scheme: ColorScheme) -> ThemePalette {
        let dark = scheme == .dark
        let accent = dark ? Color(red: 138/255, green: 198/255, blue: 167/255) : Color(red: 23/255, green: 75/255, blue: 60/255)
        return ThemePalette(
            background: dark ? Color(red: 16/255, green: 44/255, blue: 35/255) : Color(red: 246/255, green: 243/255, blue: 236/255),
            primary: dark ? Color(red: 246/255, green: 243/255, blue: 236/255) : Color(red: 23/255, green: 56/255, blue: 45/255),
            secondary: dark ? Color(red: 179/255, green: 197/255, blue: 186/255) : Color(red: 83/255, green: 99/255, blue: 87/255),
            accent: accent,
            locationAccent: dark ? Color(red: 243/255, green: 164/255, blue: 107/255) : Color(red: 156/255, green: 79/255, blue: 29/255),
            accentBlue: accent,
            alertRed: danger,
            divider: dark ? Color.white.opacity(0.12) : Color.black.opacity(0.08)
        )
    }
}

extension Font {
    /// A system font that grows with the reader's text size setting. Large sizes (titles in the
    /// forest band) grow less, so the band keeps a single line.
    static func brand(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        #if os(iOS)
        let ceiling = size * (size >= 22 ? 1.3 : 2)
        let scaled = UIFontMetrics.default.scaledValue(for: size)
        return .system(size: min(scaled, ceiling), weight: weight, design: design)
        #else
        return .system(size: size, weight: weight, design: design)
        #endif
    }
}

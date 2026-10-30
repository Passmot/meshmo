import SwiftUI

/// Forest and apricot palette, matching the Android overlay.
enum BrandTheme {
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
            alertRed: .red,
            divider: dark ? Color.white.opacity(0.12) : Color.black.opacity(0.08)
        )
    }
}

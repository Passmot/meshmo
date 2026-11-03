package com.bitchat.android.brand

import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import com.bitchat.android.ui.theme.BitchatPalette
import com.bitchat.android.ui.theme.PeerColorStyle

// Forest and apricot palette. Only colors change; upstream layout is kept
// to keep the overlay small.

private val Coral = Color(0xFFF3A46B)
private val CoralDeep = Color(0xFF9C4F1D)

/** Stand-ins for the literal colors upstream screens use directly. They follow light and dark. */
object BrandColors {
    val Forest: Color @Composable @ReadOnlyComposable get() = MaterialTheme.colorScheme.primary
    val Rust: Color @Composable @ReadOnlyComposable get() = MaterialTheme.colorScheme.tertiary
    val Muted: Color @Composable @ReadOnlyComposable get() = MaterialTheme.colorScheme.onSurfaceVariant
    val Danger: Color @Composable @ReadOnlyComposable get() = MaterialTheme.colorScheme.error
}

internal val BrandDarkColorScheme = darkColorScheme(
    primary = Color(0xFF8AC6A7),
    onPrimary = Color(0xFF102C23),
    primaryContainer = Color(0xFF245D4B),
    onPrimaryContainer = Color(0xFFD7F0E2),
    secondary = Coral,
    onSecondary = Color(0xFF2A0A00),
    secondaryContainer = Color(0xFF5A1F10),
    onSecondaryContainer = Color(0xFFFFDAD0),
    tertiary = Coral,
    onTertiary = Color.Black,
    background = Color(0xFF102C23),
    onBackground = Color(0xFFF6F3EC),
    surface = Color(0xFF17382D),
    onSurface = Color(0xFFF6F3EC),
    surfaceVariant = Color(0xFF214739),
    onSurfaceVariant = Color(0xFFB3C5BA),
    outline = Color(0xFF406351),
    outlineVariant = Color(0xFF31513F),
    error = Color(0xFFFF5A5F),
    onError = Color.Black
)

internal val BrandLightColorScheme = lightColorScheme(
    primary = Color(0xFF174B3C),
    onPrimary = Color.White,
    primaryContainer = Color(0xFFD7E8DB),
    onPrimaryContainer = Color(0xFF102C23),
    secondary = CoralDeep,
    onSecondary = Color.White,
    secondaryContainer = Color(0xFFFFE1D6),
    onSecondaryContainer = Color(0xFF4A1500),
    tertiary = CoralDeep,
    onTertiary = Color.White,
    background = Color(0xFFF6F3EC),
    onBackground = Color(0xFF17382D),
    surface = Color(0xFFEDEAE2),
    onSurface = Color(0xFF17382D),
    surfaceVariant = Color(0xFFE4E6DA),
    onSurfaceVariant = Color(0xFF536357),
    outline = Color(0xFFC2CEC1),
    outlineVariant = Color(0xFFD8DDD0),
    error = Color(0xFFB3261E),
    onError = Color.White
)

internal val BrandDarkPalette = BitchatPalette(
    inputOutline = Color(0xFF406351),
    inputOutlineFocused = Color(0xFF6A9278),
    inputSurface = Color(0xFF133126),
    inputSurfaceFocused = Color(0xFF1D4032),
    inputButton = Color(0xFF254C3B),
    textTertiary = Color(0xFF8AA591),
    accentOrange = Coral,
    accentPurple = Color(0xFFB3C5BA),
    peerColors = PeerColorStyle.Dark,
)

internal val BrandLightPalette = BitchatPalette(
    inputOutline = Color(0xFFC2CEC1),
    inputOutlineFocused = Color(0xFF799780),
    inputSurface = Color(0xFFFFFFFF),
    inputSurfaceFocused = Color(0xFFF0EEE5),
    inputButton = Color(0xFFE4E6DA),
    textTertiary = Color(0xFF6F7D6F),
    accentOrange = CoralDeep,
    accentPurple = Color(0xFF536357),
    peerColors = PeerColorStyle.Light,
)

/** Bubble colors: solid apricot for own messages, plain paper for everyone else. */
internal data class BrandBubbleColors(
    val fill: Color,
    val border: Color,
    val text: Color,
    val link: Color,
    val meta: Color,
)

internal fun brandBubbleColors(isSelf: Boolean, scheme: ColorScheme): BrandBubbleColors {
    val dark = scheme.background.luminance() < 0.5f
    return when {
        isSelf -> BrandBubbleColors(Coral, Coral, Color(0xFF102C23), Color(0xFF102C23), Color(0xB3102C23))
        dark -> BrandBubbleColors(Color(0xFF1D4032), Color(0xFF31513F), scheme.onSurface, scheme.secondary, scheme.onSurfaceVariant)
        else -> BrandBubbleColors(Color.White, Color(0xFFE4E6DA), scheme.onSurface, scheme.secondary, scheme.onSurfaceVariant)
    }
}

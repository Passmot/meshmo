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

// Graphite: a neutral dark grey under the forest band, apricot for titles and own messages,
// mint for controls (approved mockup G, 2026-11-03).
internal val BrandDarkColorScheme = darkColorScheme(
    primary = Color(0xFF8AC6A7),
    onPrimary = Color(0xFF1C1E1D),
    primaryContainer = Color(0xFF2F4A3E),
    onPrimaryContainer = Color(0xFFD7F0E2),
    secondary = Coral,
    onSecondary = Color(0xFF1C1E1D),
    secondaryContainer = Color(0xFF4A3324),
    onSecondaryContainer = Color(0xFFFFDAD0),
    tertiary = Coral,
    onTertiary = Color(0xFF1C1E1D),
    background = Color(0xFF1C1E1D),
    onBackground = Color(0xFFF2F2EF),
    surface = Color(0xFF242725),
    onSurface = Color(0xFFF2F2EF),
    surfaceVariant = Color(0xFF2A2D2B),
    onSurfaceVariant = Color(0xFFA9AEAB),
    outline = Color(0xFF4A4F4C),
    outlineVariant = Color(0xFF3A3E3C),
    error = Color(0xFFFF8A80),
    onError = Color(0xFF1C1E1D)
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
    inputOutline = Color(0xFF3A3E3C),
    inputOutlineFocused = Color(0xFF5E6461),
    inputSurface = Color(0xFF242725),
    inputSurfaceFocused = Color(0xFF2A2D2B),
    inputButton = Color(0xFF333735),
    textTertiary = Color(0xFF7F8582),
    accentOrange = Coral,
    accentPurple = Color(0xFFA9AEAB),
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
        dark -> BrandBubbleColors(Color(0xFF2A2D2B), Color(0xFF3A3E3C), scheme.onSurface, scheme.secondary, scheme.onSurfaceVariant)
        else -> BrandBubbleColors(Color.White, Color(0xFFE4E6DA), scheme.onSurface, scheme.secondary, scheme.onSurfaceVariant)
    }
}

/** True under the graphite theme. */
@Composable
@ReadOnlyComposable
internal fun brandIsDark(): Boolean = MaterialTheme.colorScheme.background.luminance() < 0.5f

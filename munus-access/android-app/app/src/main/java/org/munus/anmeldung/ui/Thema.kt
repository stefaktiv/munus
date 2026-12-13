package org.munus.anmeldung.ui

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

// Farben aus dem Munus-Logo (Gold), mit ausreichendem Kontrast für Text
private val Gold = Color(0xFF8C5E1A)
private val GoldHell = Color(0xFFF6EDDF)
private val GoldDunkel = Color(0xFFE2B66E)

private val Hell = lightColorScheme(
    primary = Gold,
    onPrimary = Color.White,
    secondaryContainer = GoldHell,
    onSecondaryContainer = Color(0xFF5A3A08),
    background = Color(0xFFFAF8F4),
    surface = Color.White,
)

private val Dunkel = darkColorScheme(
    primary = GoldDunkel,
    onPrimary = Color(0xFF3D2600),
    secondaryContainer = Color(0xFF4A3412),
    onSecondaryContainer = GoldHell,
)

@Composable
fun MunusThema(inhalt: @Composable () -> Unit) {
    MaterialTheme(colorScheme = if (isSystemInDarkTheme()) Dunkel else Hell, content = inhalt)
}

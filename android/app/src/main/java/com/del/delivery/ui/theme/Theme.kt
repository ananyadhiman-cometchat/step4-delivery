package com.del.delivery.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val LightColorScheme = lightColorScheme(
    primary = DeliveryGreen,
    onPrimary = Color.White,
    primaryContainer = DeliveryGreenContainer,
    onPrimaryContainer = Color(0xFF002204),
    secondary = DeliveryOrange,
    onSecondary = Color.White,
    secondaryContainer = DeliveryOrangeContainer,
    surface = DeliverySurface,
    onSurface = DeliveryOnSurface,
    background = Color(0xFFF0F4F0),
    onBackground = DeliveryOnSurface
)

private val DarkColorScheme = darkColorScheme(
    primary = DeliveryGreenLight,
    onPrimary = Color(0xFF003909),
    primaryContainer = Color(0xFF005314),
    onPrimaryContainer = DeliveryGreenContainer,
    secondary = Color(0xFFFFB74D),
    onSecondary = Color(0xFF3E1A00),
    surface = Color(0xFF1C1B1F),
    onSurface = Color(0xFFE6E1E5)
)

@Composable
fun DeliveryTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme
    MaterialTheme(
        colorScheme = colorScheme,
        typography = Typography,
        content = content
    )
}

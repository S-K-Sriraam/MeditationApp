import 'package:flutter/material.dart';

/// Defines the Material 3 light and dark themes for the Meditation App.
///
/// Colors are calibrated for calm visual hierarchy and strong foreground/background
/// contrast to help reduce eye strain across both bright and low-light usage.
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1F6B63),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFCDEEE9),
    onPrimaryContainer: Color(0xFF00201D),
    secondary: Color(0xFF4A635F),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCCE8E3),
    onSecondaryContainer: Color(0xFF06201C),
    tertiary: Color(0xFF7D5736),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDCC0),
    onTertiaryContainer: Color(0xFF2F1500),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF6F9F8),
    onSurface: Color(0xFF171D1C),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF0F4F3),
    surfaceContainer: Color(0xFFEAEFED),
    surfaceContainerHigh: Color(0xFFE4E9E7),
    surfaceContainerHighest: Color(0xFFDEE4E2),
    onSurfaceVariant: Color(0xFF3F4947),
    outline: Color(0xFF6F7977),
    outlineVariant: Color(0xFFBFC9C6),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2C3231),
    onInverseSurface: Color(0xFFEDF2F0),
    inversePrimary: Color(0xFF81D5CA),
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF81D5CA),
    onPrimary: Color(0xFF003732),
    primaryContainer: Color(0xFF005049),
    onPrimaryContainer: Color(0xFF9DF2E6),
    secondary: Color(0xFFB1CCC7),
    onSecondary: Color(0xFF1C3531),
    secondaryContainer: Color(0xFF334B47),
    onSecondaryContainer: Color(0xFFCCE8E3),
    tertiary: Color(0xFFF0BE8F),
    onTertiary: Color(0xFF47290C),
    tertiaryContainer: Color(0xFF623F20),
    onTertiaryContainer: Color(0xFFFFDCC0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0E1514),
    onSurface: Color(0xFFE0E6E4),
    surfaceContainerLowest: Color(0xFF090F0F),
    surfaceContainerLow: Color(0xFF161D1C),
    surfaceContainer: Color(0xFF1A2221),
    surfaceContainerHigh: Color(0xFF242D2B),
    surfaceContainerHighest: Color(0xFF2F3836),
    onSurfaceVariant: Color(0xFFBFC9C6),
    outline: Color(0xFF899390),
    outlineVariant: Color(0xFF3F4947),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE0E6E4),
    onInverseSurface: Color(0xFF2C3231),
    inversePrimary: Color(0xFF1F6B63),
  );

  /// The light theme configuration used in daylight mode.
  static ThemeData get lightTheme => _buildTheme(_lightColorScheme);

  /// The dark theme configuration used in low-light mode.
  static ThemeData get darkTheme => _buildTheme(_darkColorScheme);

  /// Returns a [ChipAnimationStyle] disabling chip motion when [disableAnimations] is true.
  static ChipAnimationStyle? chipAnimationStyle({
    required bool disableAnimations,
  }) {
    if (!disableAnimations) return null;
    return ChipAnimationStyle(
      enableAnimation: AnimationStyle.noAnimation,
      selectAnimation: AnimationStyle.noAnimation,
      avatarDrawerAnimation: AnimationStyle.noAnimation,
      deleteDrawerAnimation: AnimationStyle.noAnimation,
    );
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colorScheme.outlineVariant.withAlpha(120)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Represents the user's selected visual theme preference.
enum AppThemePreference {
  /// Bright, calming daylight palette.
  light,

  /// Low-glare palette designed to reduce eye strain in dim environments.
  dark;

  /// The Flutter [ThemeMode] corresponding to this preference.
  ThemeMode get themeMode => switch (this) {
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };

  /// Whether this preference selects dark mode.
  bool get isDark => this == AppThemePreference.dark;

  /// Human-readable label describing this theme preference.
  String get label => switch (this) {
    AppThemePreference.light => 'Light mode',
    AppThemePreference.dark => 'Dark mode',
  };
}

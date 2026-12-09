import 'dart:async';

import 'package:flutter/material.dart';
import 'package:meditation_app/data/repositories/settings_repository.dart';
import 'package:meditation_app/domain/models/app_theme_preference.dart';

/// Manages application settings state, including immediate light/dark theme switching.
class SettingsViewModel extends ChangeNotifier {
  /// Creates a [SettingsViewModel] backed by [_settingsRepository].
  ///
  /// An optional [initialTheme] may be provided so the first rendered frame
  /// already matches the user's persisted theme preference.
  SettingsViewModel({
    required this._settingsRepository,
    AppThemePreference initialTheme = AppThemePreference.light,
    bool initialBreathingGuidance = true,
    bool initialSessionChime = true,
  }) : _themePreference = initialTheme,
       _breathingGuidanceEnabled = initialBreathingGuidance,
       _sessionChimeEnabled = initialSessionChime;

  final SettingsRepository _settingsRepository;

  AppThemePreference _themePreference;
  bool _breathingGuidanceEnabled;
  bool _sessionChimeEnabled;
  bool _isLoaded = false;

  /// Current theme preference selected by the user.
  AppThemePreference get themePreference => _themePreference;

  /// Flutter [ThemeMode] derived from [themePreference].
  ThemeMode get themeMode => _themePreference.themeMode;

  /// Whether dark mode is currently active.
  bool get isDarkMode => _themePreference.isDark;

  /// Whether guided breathing phase cues are displayed during meditation.
  bool get breathingGuidanceEnabled => _breathingGuidanceEnabled;

  /// Whether completion feedback is enabled when a meditation timer finishes.
  bool get sessionChimeEnabled => _sessionChimeEnabled;

  /// Whether persisted preferences have finished loading from storage.
  bool get isLoaded => _isLoaded;

  /// Loads saved user preferences from [SettingsRepository].
  Future<void> load() async {
    _themePreference = await _settingsRepository.loadThemePreference();
    _breathingGuidanceEnabled = await _settingsRepository
        .loadBreathingGuidanceEnabled();
    _sessionChimeEnabled = await _settingsRepository.loadSessionChimeEnabled();
    _isLoaded = true;
    notifyListeners();
  }

  /// Updates [themePreference] immediately and persists the selection.
  void setThemePreference(AppThemePreference preference) {
    if (_themePreference == preference) return;
    _themePreference = preference;
    notifyListeners();
    unawaited(_settingsRepository.saveThemePreference(preference));
  }

  /// Switches immediately between dark mode (`true`) and light mode (`false`).
  void setDarkMode(bool enabled) {
    setThemePreference(
      enabled ? AppThemePreference.dark : AppThemePreference.light,
    );
  }

  /// Toggles immediately between light and dark themes.
  void toggleTheme() {
    setDarkMode(!isDarkMode);
  }

  /// Updates whether guided breathing cues are [enabled] and persists it.
  void setBreathingGuidanceEnabled(bool enabled) {
    if (_breathingGuidanceEnabled == enabled) return;
    _breathingGuidanceEnabled = enabled;
    notifyListeners();
    unawaited(_settingsRepository.saveBreathingGuidanceEnabled(enabled));
  }

  /// Updates whether completion feedback is [enabled] and persists it.
  void setSessionChimeEnabled(bool enabled) {
    if (_sessionChimeEnabled == enabled) return;
    _sessionChimeEnabled = enabled;
    notifyListeners();
    unawaited(_settingsRepository.saveSessionChimeEnabled(enabled));
  }
}

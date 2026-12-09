import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/domain/models/app_theme_preference.dart';

/// Repository managing persistent user appearance and session preferences.
class SettingsRepository {
  /// Creates a [SettingsRepository] backed by [_storage].
  SettingsRepository({required this._storage});

  static const String _themeKey = 'settings.theme_preference';
  static const String _breathingGuidanceKey = 'settings.breathing_guidance';
  static const String _sessionChimeKey = 'settings.session_chime';

  final PreferencesStorageService _storage;

  /// Loads the saved [AppThemePreference], defaulting to [AppThemePreference.light].
  Future<AppThemePreference> loadThemePreference() async {
    final raw = await _storage.getString(_themeKey);
    return switch (raw) {
      'dark' => AppThemePreference.dark,
      _ => AppThemePreference.light,
    };
  }

  /// Persists the user's selected [preference].
  Future<void> saveThemePreference(AppThemePreference preference) {
    return _storage.setString(_themeKey, preference.name);
  }

  /// Loads whether guided breathing cues are enabled during meditation.
  Future<bool> loadBreathingGuidanceEnabled() async {
    return (await _storage.getBool(_breathingGuidanceKey)) ?? true;
  }

  /// Persists whether guided breathing cues are [enabled].
  Future<void> saveBreathingGuidanceEnabled(bool enabled) {
    return _storage.setBool(_breathingGuidanceKey, enabled);
  }

  /// Loads whether the completion chime preference is enabled.
  Future<bool> loadSessionChimeEnabled() async {
    return (await _storage.getBool(_sessionChimeKey)) ?? true;
  }

  /// Persists whether the completion chime preference is [enabled].
  Future<void> saveSessionChimeEnabled(bool enabled) {
    return _storage.setBool(_sessionChimeKey, enabled);
  }
}

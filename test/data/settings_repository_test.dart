import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_app/data/repositories/settings_repository.dart';
import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/domain/models/app_theme_preference.dart';

void main() {
  group('SettingsRepository', () {
    late InMemoryPreferencesStorageService storage;
    late SettingsRepository repository;

    setUp(() {
      storage = InMemoryPreferencesStorageService();
      repository = SettingsRepository(storage: storage);
    });

    test('returns default preferences when storage is empty', () async {
      expect(await repository.loadThemePreference(), AppThemePreference.light);
      expect(await repository.loadBreathingGuidanceEnabled(), isTrue);
      expect(await repository.loadSessionChimeEnabled(), isTrue);
    });

    test('persists and restores dark and light theme preferences', () async {
      await repository.saveThemePreference(AppThemePreference.dark);
      expect(await repository.loadThemePreference(), AppThemePreference.dark);

      await repository.saveThemePreference(AppThemePreference.light);
      expect(await repository.loadThemePreference(), AppThemePreference.light);
    });

    test('persists breathing guidance and session chime toggles', () async {
      await repository.saveBreathingGuidanceEnabled(false);
      await repository.saveSessionChimeEnabled(false);

      expect(await repository.loadBreathingGuidanceEnabled(), isFalse);
      expect(await repository.loadSessionChimeEnabled(), isFalse);
    });
  });
}

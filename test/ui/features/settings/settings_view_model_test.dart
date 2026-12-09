import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_app/data/repositories/settings_repository.dart';
import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/domain/models/app_theme_preference.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';

void main() {
  group('SettingsViewModel', () {
    late InMemoryPreferencesStorageService storage;
    late SettingsRepository repository;
    late SettingsViewModel viewModel;

    setUp(() {
      storage = InMemoryPreferencesStorageService();
      repository = SettingsRepository(storage: storage);
      viewModel = SettingsViewModel(settingsRepository: repository);
    });

    test('starts in light mode by default', () {
      expect(viewModel.themePreference, AppThemePreference.light);
      expect(viewModel.themeMode, ThemeMode.light);
      expect(viewModel.isDarkMode, isFalse);
    });

    test('switches theme immediately and notifies listeners synchronously', () {
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.setDarkMode(true);

      expect(viewModel.isDarkMode, isTrue);
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(notifications, 1);

      viewModel.toggleTheme();

      expect(viewModel.isDarkMode, isFalse);
      expect(viewModel.themeMode, ThemeMode.light);
      expect(notifications, 2);
    });

    test('does not notify when selecting the already active theme', () {
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.setThemePreference(AppThemePreference.light);

      expect(notifications, 0);
    });

    test('loads persisted preferences from repository', () async {
      await repository.saveThemePreference(AppThemePreference.dark);
      await repository.saveBreathingGuidanceEnabled(false);
      await repository.saveSessionChimeEnabled(false);

      await viewModel.load();

      expect(viewModel.isLoaded, isTrue);
      expect(viewModel.isDarkMode, isTrue);
      expect(viewModel.breathingGuidanceEnabled, isFalse);
      expect(viewModel.sessionChimeEnabled, isFalse);
    });
  });
}

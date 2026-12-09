import 'package:flutter/material.dart';
import 'package:meditation_app/app.dart';
import 'package:meditation_app/data/repositories/meditation_repository.dart';
import 'package:meditation_app/data/repositories/settings_repository.dart';
import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/ui/features/home/view_models/home_view_model.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';
import 'package:meditation_app/ui/features/timer/view_models/timer_view_model.dart';

/// Application entry point initializing repositories, ViewModels, and UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = SharedPreferencesStorageService();
  final settingsRepository = SettingsRepository(storage: storageService);
  final meditationRepository = MeditationRepository(storage: storageService);

  final settingsViewModel = SettingsViewModel(
    settingsRepository: settingsRepository,
  );
  final homeViewModel = HomeViewModel(
    meditationRepository: meditationRepository,
  );
  final timerViewModel = TimerViewModel(
    onSessionCompleted: homeViewModel.recordCompletedSession,
  );

  await Future.wait([settingsViewModel.load(), homeViewModel.load()]);

  runApp(
    MeditationApp(
      settingsViewModel: settingsViewModel,
      homeViewModel: homeViewModel,
      timerViewModel: timerViewModel,
    ),
  );
}

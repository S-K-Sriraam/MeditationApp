import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_app/app.dart';
import 'package:meditation_app/data/repositories/meditation_repository.dart';
import 'package:meditation_app/data/repositories/settings_repository.dart';
import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/ui/features/home/view_models/home_view_model.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';
import 'package:meditation_app/ui/features/timer/view_models/timer_view_model.dart';

void main() {
  Widget buildTestApp({
    required SettingsViewModel settingsViewModel,
    required HomeViewModel homeViewModel,
    required TimerViewModel timerViewModel,
  }) {
    return MeditationApp(
      settingsViewModel: settingsViewModel,
      homeViewModel: homeViewModel,
      timerViewModel: timerViewModel,
    );
  }

  Future<void> expectAccessibilityGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  group('MeditationApp Theme Switching & Accessibility', () {
    late InMemoryPreferencesStorageService storage;
    late SettingsViewModel settingsViewModel;
    late HomeViewModel homeViewModel;
    late TimerViewModel timerViewModel;

    setUp(() {
      storage = InMemoryPreferencesStorageService();
      final settingsRepo = SettingsRepository(storage: storage);
      final meditationRepo = MeditationRepository(storage: storage);
      settingsViewModel = SettingsViewModel(settingsRepository: settingsRepo);
      homeViewModel = HomeViewModel(meditationRepository: meditationRepo);
      timerViewModel = TimerViewModel(
        onSessionCompleted: homeViewModel.recordCompletedSession,
      );
    });

    tearDown(() {
      timerViewModel.dispose();
    });

    testWidgets(
      'provides a Theme switch in Settings that changes light/dark mode immediately',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestApp(
            settingsViewModel: settingsViewModel,
            homeViewModel: homeViewModel,
            timerViewModel: timerViewModel,
          ),
        );

        // Verify initial theme is Light mode on the Meditate screen.
        BuildContext scaffoldContext = tester.element(
          find.text('Find your calm'),
        );
        expect(Theme.of(scaffoldContext).brightness, Brightness.light);

        // Navigate to Settings tab.
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();

        // Verify the Theme switch exists in Settings.
        final themeSwitch = find.byKey(const Key('theme_switch'));
        expect(themeSwitch, findsOneWidget);
        expect(find.text('Theme'), findsOneWidget);
        expect(find.text('Light mode • Calm daylight palette'), findsOneWidget);

        // Toggle Theme switch to Dark mode.
        await tester.tap(themeSwitch);
        await tester.pumpAndSettle();

        // Theme updates immediately without refreshing or restarting the app.
        BuildContext settingsContext = tester.element(find.text('Appearance'));
        expect(Theme.of(settingsContext).brightness, Brightness.dark);
        expect(find.text('Dark mode • Low-glare palette'), findsOneWidget);

        // Navigate back to Meditate and verify Dark theme persists across views.
        await tester.tap(find.text('Meditate'));
        await tester.pumpAndSettle();
        scaffoldContext = tester.element(find.text('Find your calm'));
        expect(Theme.of(scaffoldContext).brightness, Brightness.dark);

        // Return to Settings and switch back to Light mode via the option card.
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Light mode'));
        await tester.pumpAndSettle();

        settingsContext = tester.element(find.text('Appearance'));
        expect(Theme.of(settingsContext).brightness, Brightness.light);
        expect(find.text('Light mode • Calm daylight palette'), findsOneWidget);
      },
    );

    testWidgets(
      'starting a guided session opens Timer and controls start, pause, and reset',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestApp(
            settingsViewModel: settingsViewModel,
            homeViewModel: homeViewModel,
            timerViewModel: timerViewModel,
          ),
        );

        expect(find.text('Morning Clarity'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Start').first);
        await tester.pumpAndSettle();

        expect(find.text('Meditation Timer'), findsOneWidget);
        expect(find.text('05:00'), findsOneWidget);

        final primaryBtn = find.byKey(const Key('timer_primary_button'));
        await tester.ensureVisible(primaryBtn);
        await tester.tap(primaryBtn);
        await tester.pump();
        expect(
          find.descendant(of: primaryBtn, matching: find.text('Pause')),
          findsOneWidget,
        );

        await tester.pump(const Duration(seconds: 2));
        expect(find.text('04:58'), findsOneWidget);

        await tester.tap(primaryBtn);
        await tester.pump();
        expect(
          find.descendant(of: primaryBtn, matching: find.text('Resume')),
          findsOneWidget,
        );

        final resetBtn = find.byKey(const Key('timer_reset_button'));
        await tester.ensureVisible(resetBtn);
        await tester.tap(resetBtn);
        await tester.pump();
        expect(find.text('05:00'), findsOneWidget);
      },
    );

    testWidgets(
      'meets accessibility guidelines across all tabs in light and dark themes',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            buildTestApp(
              settingsViewModel: settingsViewModel,
              homeViewModel: homeViewModel,
              timerViewModel: timerViewModel,
            ),
          );

          // Light theme checks across Meditate, Timer, Settings.
          await expectAccessibilityGuidelines(tester);

          await tester.tap(find.text('Timer'));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);

          await tester.tap(find.text('Settings'));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);

          // Switch to Dark theme and re-check Settings, Timer, Meditate.
          await tester.tap(find.byKey(const Key('theme_switch')));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);

          await tester.tap(find.text('Timer'));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);

          await tester.tap(find.text('Meditate'));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'renders cleanly at 2.0x text scaling on a compact viewport without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        await tester.pumpWidget(
          buildTestApp(
            settingsViewModel: settingsViewModel,
            homeViewModel: homeViewModel,
            timerViewModel: timerViewModel,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Timer'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}

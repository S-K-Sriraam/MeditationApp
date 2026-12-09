import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';
import 'package:meditation_app/ui/features/timer/view_models/timer_view_model.dart';

void main() {
  group('TimerViewModel', () {
    test('formats duration presets and loads custom sessions', () {
      final viewModel = TimerViewModel();
      addTearDown(viewModel.dispose);

      expect(viewModel.formattedRemaining, '05:00');

      viewModel.selectDurationMinutes(10);
      expect(viewModel.formattedRemaining, '10:00');
      expect(viewModel.remainingSeconds, 600);

      const session = MeditationSession(
        id: 'sleep',
        title: 'Night Drift',
        subtitle: 'Wind down gently.',
        category: MeditationCategory.sleep,
        durationMinutes: 15,
        guidancePrompt: 'Breathe slowly.',
      );
      viewModel.loadSession(session);
      expect(viewModel.activeSession, session);
      expect(viewModel.formattedRemaining, '15:00');
    });

    test('cycles breathing phases and notifies on completion', () async {
      var recordedMinutes = 0;
      final viewModel = TimerViewModel(
        onSessionCompleted: (minutes) async {
          recordedMinutes = minutes;
        },
      );
      addTearDown(viewModel.dispose);

      viewModel.selectDurationMinutes(1);
      viewModel.start();

      expect(viewModel.isRunning, isTrue);
      expect(viewModel.breathingPhase, BreathingPhase.inhale);

      for (var i = 0; i < 4; i++) {
        viewModel.tick();
      }
      expect(viewModel.breathingPhase, BreathingPhase.hold);

      for (var i = 0; i < 4; i++) {
        viewModel.tick();
      }
      expect(viewModel.breathingPhase, BreathingPhase.exhale);

      for (var i = 0; i < 52; i++) {
        viewModel.tick();
      }

      expect(viewModel.remainingSeconds, 0);
      expect(viewModel.isRunning, isFalse);
      expect(viewModel.isCompleted, isTrue);
      expect(recordedMinutes, 1);
    });
  });
}

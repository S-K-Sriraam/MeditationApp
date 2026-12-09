import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';

/// Guided breathwork cadence phases cycled during an active meditation timer.
enum BreathingPhase {
  /// Slow inhalation phase (4 seconds).
  inhale('Inhale slowly'),

  /// Gentle pause phase (4 seconds).
  hold('Hold softly'),

  /// Unhurried exhalation phase (4 seconds).
  exhale('Exhale fully');

  const BreathingPhase(this.cue);

  /// User-facing prompt displayed for this breathing phase.
  final String cue;
}

/// Manages countdown timing, breathing cues, and session selection for meditation.
class TimerViewModel extends ChangeNotifier {
  /// Creates a [TimerViewModel] with an optional [_onSessionCompleted] callback.
  TimerViewModel({this._onSessionCompleted, MeditationSession? initialSession})
    : _activeSession = initialSession,
      _durationMinutes = initialSession?.durationMinutes ?? 5,
      _remainingSeconds = (initialSession?.durationMinutes ?? 5) * 60;

  /// Standard selectable duration presets in minutes.
  static const List<int> durationPresets = [1, 5, 10, 15, 20];

  final Future<void> Function(int durationMinutes)? _onSessionCompleted;

  Timer? _ticker;
  MeditationSession? _activeSession;
  int _durationMinutes;
  int _remainingSeconds;
  bool _isRunning = false;
  bool _isCompleted = false;

  /// Currently loaded [MeditationSession], or `null` for a custom timer.
  MeditationSession? get activeSession => _activeSession;

  /// Selected session duration in minutes.
  int get durationMinutes => _durationMinutes;

  /// Remaining countdown seconds.
  int get remainingSeconds => _remainingSeconds;

  /// Total duration in seconds for the current session.
  int get totalSeconds => _durationMinutes * 60;

  /// Whether the countdown timer is actively ticking.
  bool get isRunning => _isRunning;

  /// Whether the current session has reached completion.
  bool get isCompleted => _isCompleted;

  /// Whether the timer has started and still has elapsed progress before finishing.
  bool get hasStarted =>
      !_isCompleted && _remainingSeconds < _durationMinutes * 60;

  /// Normalized completion progress from `0.0` (start) to `1.0` (done).
  double get progress {
    final total = totalSeconds;
    if (total <= 0) return 0;
    return ((total - _remainingSeconds) / total).clamp(0.0, 1.0);
  }

  /// Remaining countdown formatted as `MM:SS`.
  String get formattedRemaining {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  /// Current [BreathingPhase] derived from elapsed meditation seconds.
  BreathingPhase get breathingPhase {
    final elapsed = totalSeconds - _remainingSeconds;
    final cycleSecond = elapsed % 12;
    if (cycleSecond < 4) return BreathingPhase.inhale;
    if (cycleSecond < 8) return BreathingPhase.hold;
    return BreathingPhase.exhale;
  }

  /// Loads [session] into the timer, resetting countdown state cleanly.
  void loadSession(MeditationSession session) {
    _cancelTicker();
    _activeSession = session;
    _durationMinutes = session.durationMinutes;
    _remainingSeconds = session.durationMinutes * 60;
    _isRunning = false;
    _isCompleted = false;
    notifyListeners();
  }

  /// Updates the timer to [minutes] and resets countdown progress.
  void selectDurationMinutes(int minutes) {
    if (minutes <= 0) return;
    _cancelTicker();
    _durationMinutes = minutes;
    _remainingSeconds = minutes * 60;
    _isRunning = false;
    _isCompleted = false;
    notifyListeners();
  }

  /// Starts or resumes the meditation countdown.
  void start() {
    if (_isRunning) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _durationMinutes * 60;
    }
    _isCompleted = false;
    _isRunning = true;
    notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      tick();
    });
  }

  /// Advances the countdown by one second; exposed for deterministic testing.
  @visibleForTesting
  void tick() {
    if (!_isRunning) return;
    if (_remainingSeconds > 1) {
      _remainingSeconds -= 1;
      notifyListeners();
      return;
    }

    _remainingSeconds = 0;
    _isRunning = false;
    _isCompleted = true;
    _cancelTicker();
    notifyListeners();

    final callback = _onSessionCompleted;
    if (callback != null) {
      unawaited(callback(_durationMinutes));
    }
  }

  /// Pauses an active countdown without losing remaining time.
  void pause() {
    if (!_isRunning) return;
    _cancelTicker();
    _isRunning = false;
    notifyListeners();
  }

  /// Resets the countdown back to the full [durationMinutes].
  void reset() {
    _cancelTicker();
    _isRunning = false;
    _isCompleted = false;
    _remainingSeconds = _durationMinutes * 60;
    notifyListeners();
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _cancelTicker();
    super.dispose();
  }
}

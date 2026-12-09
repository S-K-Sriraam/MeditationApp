import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';
import 'package:meditation_app/domain/models/meditation_stats.dart';

/// Repository providing curated meditation sessions and tracking user progress.
class MeditationRepository {
  /// Creates a [MeditationRepository] backed by [_storage].
  MeditationRepository({required this._storage});

  static const String _completedSessionsKey = 'meditation.completed_sessions';
  static const String _totalMinutesKey = 'meditation.total_minutes';

  final PreferencesStorageService _storage;

  static const List<MeditationSession> _curatedSessions = [
    MeditationSession(
      id: 'morning-clarity',
      title: 'Morning Clarity',
      subtitle: 'Set a grounded intention before the day begins.',
      category: MeditationCategory.mindfulness,
      durationMinutes: 5,
      guidancePrompt: 'Notice the weight of your body and take three slow, unhurried breaths.',
    ),
    MeditationSession(
      id: 'box-breathing',
      title: 'Calm Box Breathing',
      subtitle: 'Steady four-count inhales and exhales to soothe tension.',
      category: MeditationCategory.breathing,
      durationMinutes: 10,
      guidancePrompt: 'Follow a gentle rhythm: inhale calmly, pause softly, and exhale completely.',
    ),
    MeditationSession(
      id: 'deep-focus',
      title: 'Mindful Focus Reset',
      subtitle: 'Clear mental clutter and return to single-point awareness.',
      category: MeditationCategory.focus,
      durationMinutes: 15,
      guidancePrompt: 'Whenever thoughts wander, acknowledge them kindly and return to the breath.',
    ),
    MeditationSession(
      id: 'evening-unwind',
      title: 'Evening Unwind',
      subtitle: 'Soften your shoulders and release the pace of the day.',
      category: MeditationCategory.sleep,
      durationMinutes: 20,
      guidancePrompt: 'Allow each exhale to feel slightly longer and heavier than the inhale.',
    ),
  ];

  /// Returns the unmodifiable list of curated [MeditationSession] items.
  List<MeditationSession> getSessions() =>
      List<MeditationSession>.unmodifiable(_curatedSessions);

  /// Loads the user's persisted [MeditationStats].
  Future<MeditationStats> loadStats() async {
    final completed = await _storage.getInt(_completedSessionsKey) ?? 0;
    final minutes = await _storage.getInt(_totalMinutesKey) ?? 0;
    return MeditationStats(completedSessions: completed, totalMinutes: minutes);
  }

  /// Records a completed session of [durationMinutes] and returns updated stats.
  Future<MeditationStats> recordCompletedSession(int durationMinutes) async {
    final current = await loadStats();
    final safeMinutes = durationMinutes < 1 ? 1 : durationMinutes;
    final updated = current.copyWith(
      completedSessions: current.completedSessions + 1,
      totalMinutes: current.totalMinutes + safeMinutes,
    );
    await _storage.setInt(_completedSessionsKey, updated.completedSessions);
    await _storage.setInt(_totalMinutesKey, updated.totalMinutes);
    return updated;
  }
}

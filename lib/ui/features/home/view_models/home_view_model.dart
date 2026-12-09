import 'package:flutter/foundation.dart';
import 'package:meditation_app/data/repositories/meditation_repository.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';
import 'package:meditation_app/domain/models/meditation_stats.dart';

/// Manages the curated meditation catalog, category filters, and user statistics.
class HomeViewModel extends ChangeNotifier {
  /// Creates a [HomeViewModel] backed by [meditationRepository].
  HomeViewModel({required MeditationRepository meditationRepository})
    : _meditationRepository = meditationRepository,
      _allSessions = meditationRepository.getSessions();

  final MeditationRepository _meditationRepository;
  final List<MeditationSession> _allSessions;

  MeditationCategory? _selectedCategory;
  MeditationStats _stats = const MeditationStats();

  /// Currently selected category filter, or `null` when showing all sessions.
  MeditationCategory? get selectedCategory => _selectedCategory;

  /// Cumulative meditation practice statistics for the user.
  MeditationStats get stats => _stats;

  /// Sessions matching the active [selectedCategory] filter.
  List<MeditationSession> get sessions {
    final category = _selectedCategory;
    if (category == null) return _allSessions;
    return List<MeditationSession>.unmodifiable(
      _allSessions.where((session) => session.category == category),
    );
  }

  /// Loads persisted meditation statistics from [MeditationRepository].
  Future<void> load() async {
    _stats = await _meditationRepository.loadStats();
    notifyListeners();
  }

  /// Filters the visible sessions by [category], or clears the filter when `null`.
  void selectCategory(MeditationCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  /// Records a completed session of [durationMinutes] and refreshes [stats].
  Future<void> recordCompletedSession(int durationMinutes) async {
    _stats = await _meditationRepository.recordCompletedSession(
      durationMinutes,
    );
    notifyListeners();
  }
}

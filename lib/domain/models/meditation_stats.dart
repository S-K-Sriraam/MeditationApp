import 'package:flutter/foundation.dart';

/// Immutable summary of a user's completed meditation practice.
@immutable
class MeditationStats {
  /// Creates a [MeditationStats] snapshot.
  const MeditationStats({this.completedSessions = 0, this.totalMinutes = 0});

  /// Total number of meditation sessions completed by the user.
  final int completedSessions;

  /// Cumulative number of mindful minutes completed across sessions.
  final int totalMinutes;

  /// Returns a copy of these statistics with updated fields.
  MeditationStats copyWith({int? completedSessions, int? totalMinutes}) {
    return MeditationStats(
      completedSessions: completedSessions ?? this.completedSessions,
      totalMinutes: totalMinutes ?? this.totalMinutes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeditationStats &&
          runtimeType == other.runtimeType &&
          completedSessions == other.completedSessions &&
          totalMinutes == other.totalMinutes;

  @override
  int get hashCode => Object.hash(completedSessions, totalMinutes);
}

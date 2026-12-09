import 'package:flutter/foundation.dart';

/// Categories of guided meditation sessions available in the app.
enum MeditationCategory {
  /// Open-awareness and present-moment mindfulness exercises.
  mindfulness,

  /// Structured breathwork cadences for grounding and calm.
  breathing,

  /// Clarity and sustained-attention meditations.
  focus,

  /// Wind-down practices preparing the mind for rest.
  sleep;

  /// Display title for this category.
  String get displayName => switch (this) {
    MeditationCategory.mindfulness => 'Mindfulness',
    MeditationCategory.breathing => 'Breathing',
    MeditationCategory.focus => 'Focus',
    MeditationCategory.sleep => 'Sleep',
  };
}

/// Immutable domain representation of a guided meditation session.
@immutable
class MeditationSession {
  /// Creates a [MeditationSession] with the given metadata and guidance cue.
  const MeditationSession({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.durationMinutes,
    required this.guidancePrompt,
  });

  /// Unique identifier for the session.
  final String id;

  /// Concise display title for the session.
  final String title;

  /// Short description summarizing the session's focus.
  final String subtitle;

  /// Thematic category of the session.
  final MeditationCategory category;

  /// Default duration of the session in minutes.
  final int durationMinutes;

  /// Gentle prompt shown to the user while the session is active.
  final String guidancePrompt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeditationSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          subtitle == other.subtitle &&
          category == other.category &&
          durationMinutes == other.durationMinutes &&
          guidancePrompt == other.guidancePrompt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subtitle,
    category,
    durationMinutes,
    guidancePrompt,
  );
}

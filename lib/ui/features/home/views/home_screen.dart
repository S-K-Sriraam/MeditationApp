import 'package:flutter/material.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';
import 'package:meditation_app/ui/core/theme/app_theme.dart';
import 'package:meditation_app/ui/features/home/view_models/home_view_model.dart';

/// Displays the user's mindfulness summary and curated meditation sessions.
class HomeScreen extends StatelessWidget {
  /// Creates a [HomeScreen] backed by [viewModel].
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.onStartSession,
  });

  /// ViewModel providing meditation sessions, filters, and practice statistics.
  final HomeViewModel viewModel;

  /// Callback invoked when the user selects a [MeditationSession] to begin.
  final ValueChanged<MeditationSession> onStartSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chipAnimationStyle = AppTheme.chipAnimationStyle(
      disableAnimations: MediaQuery.disableAnimationsOf(context),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Serene')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final stats = viewModel.stats;
          final sessions = viewModel.sessions;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Find your calm',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Take a few quiet minutes to breathe and reset.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Sessions',
                          value: '${stats.completedSessions}',
                          foregroundColor: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: colorScheme.onPrimaryContainer.withAlpha(50),
                      ),
                      Expanded(
                        child: _StatTile(
                          label: 'Mindful minutes',
                          value: '${stats.totalMinutes}',
                          foregroundColor: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  'Guided Sessions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    chipAnimationStyle: chipAnimationStyle,
                    label: const Text('All'),
                    selected: viewModel.selectedCategory == null,
                    onSelected: (_) => viewModel.selectCategory(null),
                  ),
                  for (final category in MeditationCategory.values)
                    FilterChip(
                      chipAnimationStyle: chipAnimationStyle,
                      label: Text(category.displayName),
                      selected: viewModel.selectedCategory == category,
                      onSelected: (_) => viewModel.selectCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final session in sessions) ...[
                _SessionCard(
                  session: session,
                  onStart: () => onStartSession(session),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.foregroundColor,
  });

  final String label;
  final String value;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$value $label',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: foregroundColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: foregroundColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.onStart});

  final MeditationSession session;
  final VoidCallback onStart;

  IconData _iconForCategory(MeditationCategory category) => switch (category) {
    MeditationCategory.mindfulness => Icons.spa_outlined,
    MeditationCategory.breathing => Icons.air_rounded,
    MeditationCategory.focus => Icons.center_focus_strong_outlined,
    MeditationCategory.sleep => Icons.bedtime_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final startButton = FilledButton.tonalIcon(
      onPressed: onStart,
      style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
      icon: const Icon(Icons.play_arrow_rounded, size: 20),
      label: Semantics(
        label: 'Start ${session.title}, ${session.durationMinutes} minutes',
        excludeSemantics: true,
        child: const Text('Start'),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          session.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          session.subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${session.category.displayName} • ${session.durationMinutes} min',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final iconBox = ExcludeSemantics(
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          _iconForCategory(session.category),
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useCompactStacked =
                textScale >= 1.4 || constraints.maxWidth < 330;

            if (useCompactStacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      iconBox,
                      const SizedBox(width: 14),
                      Expanded(child: details),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: startButton),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                iconBox,
                const SizedBox(width: 14),
                Expanded(child: details),
                const SizedBox(width: 12),
                startButton,
              ],
            );
          },
        ),
      ),
    );
  }
}

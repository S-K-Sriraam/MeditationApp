import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meditation_app/ui/core/theme/app_theme.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';
import 'package:meditation_app/ui/features/timer/view_models/timer_view_model.dart';

/// Displays an interactive meditation countdown timer and guided breathing ring.
class TimerScreen extends StatefulWidget {
  /// Creates a [TimerScreen] driven by [viewModel] and [settingsViewModel].
  const TimerScreen({
    super.key,
    required this.viewModel,
    required this.settingsViewModel,
    this.headingFocusNode,
  });

  /// ViewModel controlling countdown timing and active session state.
  final TimerViewModel viewModel;

  /// ViewModel supplying breathing guidance and completion preferences.
  final SettingsViewModel settingsViewModel;

  /// Optional focus node targeted when a session is launched from another tab.
  final FocusNode? headingFocusNode;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  bool _wasCompleted = false;

  @override
  void initState() {
    super.initState();
    _wasCompleted = widget.viewModel.isCompleted;
    widget.viewModel.addListener(_handleTimerUpdates);
  }

  @override
  void didUpdateWidget(covariant TimerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_handleTimerUpdates);
      _wasCompleted = widget.viewModel.isCompleted;
      widget.viewModel.addListener(_handleTimerUpdates);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_handleTimerUpdates);
    super.dispose();
  }

  void _handleTimerUpdates() {
    final completedNow = widget.viewModel.isCompleted;
    if (completedNow &&
        !_wasCompleted &&
        widget.settingsViewModel.sessionChimeEnabled) {
      unawaited(HapticFeedback.mediumImpact());
      unawaited(SystemSound.play(SystemSoundType.click));
    }
    _wasCompleted = completedNow;
  }

  String _formatSpokenRemaining(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final parts = <String>[];
    if (minutes > 0) {
      parts.add('$minutes ${minutes == 1 ? 'minute' : 'minutes'}');
    }
    if (seconds > 0 || minutes == 0) {
      parts.add('$seconds ${seconds == 1 ? 'second' : 'seconds'}');
    }
    return '${parts.join(' ')} remaining';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final chipAnimationStyle = AppTheme.chipAnimationStyle(
      disableAnimations: disableAnimations,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Meditation Timer')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.viewModel,
          widget.settingsViewModel,
        ]),
        builder: (context, _) {
          final session = widget.viewModel.activeSession;
          final showBreathing =
              widget.settingsViewModel.breathingGuidanceEnabled &&
              widget.viewModel.isRunning;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Focus(
                          focusNode: widget.headingFocusNode,
                          child: Semantics(
                            header: true,
                            child: Text(
                              session?.title ?? 'Open Mindfulness',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          session?.guidancePrompt ?? 'Rest your attention gently on the natural rhythm of each breath.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final minutes in TimerViewModel.durationPresets)
                        ChoiceChip(
                          chipAnimationStyle: chipAnimationStyle,
                          label: Text('$minutes min'),
                          selected: widget.viewModel.durationMinutes == minutes,
                          onSelected: widget.viewModel.isRunning
                              ? null
                              : (_) => widget.viewModel.selectDurationMinutes(
                                  minutes,
                                ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Semantics(
                    container: true,
                    label:
                        'Meditation timer, ${_formatSpokenRemaining(widget.viewModel.remainingSeconds)}',
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 208,
                        height: 208,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (showBreathing && !disableAnimations)
                              AnimatedScale(
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.easeInOut,
                                scale:
                                    widget.viewModel.breathingPhase ==
                                        BreathingPhase.exhale
                                    ? 0.94
                                    : 1.04,
                                child: Container(
                                  width: 178,
                                  height: 178,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorScheme.primaryContainer
                                        .withAlpha(110),
                                  ),
                                ),
                              ),
                            CustomPaint(
                              size: const Size(200, 200),
                              painter: _TimerRingPainter(
                                progress: widget.viewModel.progress,
                                trackColor: colorScheme.outline,
                                progressColor: colorScheme.primary,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.viewModel.formattedRemaining,
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: _StatusCueBanner(
                    viewModel: widget.viewModel,
                    settingsViewModel: widget.settingsViewModel,
                    showBreathing: showBreathing,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      key: const Key('timer_primary_button'),
                      onPressed: widget.viewModel.isRunning
                          ? widget.viewModel.pause
                          : widget.viewModel.start,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(140, 48),
                      ),
                      icon: Icon(
                        widget.viewModel.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        widget.viewModel.isRunning
                            ? 'Pause'
                            : (widget.viewModel.hasStarted
                                  ? 'Resume'
                                  : 'Start'),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('timer_reset_button'),
                      onPressed: widget.viewModel.reset,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(116, 48),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusCueBanner extends StatelessWidget {
  const _StatusCueBanner({
    required this.viewModel,
    required this.settingsViewModel,
    required this.showBreathing,
  });

  final TimerViewModel viewModel;
  final SettingsViewModel settingsViewModel;
  final bool showBreathing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (showBreathing) {
      return Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          viewModel.breathingPhase.cue,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (viewModel.isCompleted) {
      return Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          settingsViewModel.sessionChimeEnabled
              ? 'Session complete • Chime'
              : 'Session complete',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Text(
      viewModel.hasStarted
          ? 'Paused'
          : '${viewModel.durationMinutes} min session',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  const _TimerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const progressStrokeWidth = 10.0;
    const trackStrokeWidth = 4.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - progressStrokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = trackStrokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = progressStrokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

import 'package:flutter/material.dart';
import 'package:meditation_app/domain/models/app_theme_preference.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';

/// Displays application settings, including the immediate Light/Dark theme switch.
class SettingsScreen extends StatelessWidget {
  /// Creates a [SettingsScreen] connected to [viewModel].
  const SettingsScreen({super.key, required this.viewModel});

  /// ViewModel controlling theme mode and session preferences.
  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final isDark = viewModel.isDarkMode;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionHeader(title: 'Appearance'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const Key('theme_switch'),
                        secondary: Icon(
                          isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Theme'),
                        subtitle: Text(
                          isDark
                              ? 'Dark mode • Low-glare palette'
                              : 'Light mode • Calm daylight palette',
                        ),
                        value: isDark,
                        onChanged: viewModel.setDarkMode,
                      ),
                      Divider(
                        height: 1,
                        color: colorScheme.outlineVariant.withAlpha(120),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ThemeOptionSummary(
                                label: AppThemePreference.light.label,
                                isSelected: !isDark,
                                previewColor: const Color(0xFFF6F9F8),
                                accentColor: const Color(0xFF1F6B63),
                                onTap: () => viewModel.setThemePreference(
                                  AppThemePreference.light,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ThemeOptionSummary(
                                label: AppThemePreference.dark.label,
                                isSelected: isDark,
                                previewColor: const Color(0xFF0E1514),
                                accentColor: const Color(0xFF81D5CA),
                                onTap: () => viewModel.setThemePreference(
                                  AppThemePreference.dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionHeader(title: 'Meditation Preferences'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const Key('breathing_guidance_switch'),
                        secondary: Icon(
                          Icons.air_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Breathing guidance'),
                        subtitle: const Text(
                          'Show inhale, hold, and exhale cues during sessions',
                        ),
                        value: viewModel.breathingGuidanceEnabled,
                        onChanged: viewModel.setBreathingGuidanceEnabled,
                      ),
                      Divider(
                        height: 1,
                        color: colorScheme.outlineVariant.withAlpha(120),
                      ),
                      SwitchListTile(
                        key: const Key('session_chime_switch'),
                        secondary: Icon(
                          Icons.notifications_none_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Completion chime'),
                        subtitle: const Text(
                          'Play subtle feedback when your meditation timer finishes',
                        ),
                        value: viewModel.sessionChimeEnabled,
                        onChanged: viewModel.setSessionChimeEnabled,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionHeader(title: 'About'),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.self_improvement_outlined,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Serene Meditation'),
                    subtitle: const Text(
                      'Theme changes apply immediately without restarting the app.',
                    ),
                    trailing: Text(
                      'v1.0.0',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ThemeOptionSummary extends StatelessWidget {
  const _ThemeOptionSummary({
    required this.label,
    required this.isSelected,
    required this.previewColor,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color previewColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: previewColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: accentColor, width: 3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 4),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

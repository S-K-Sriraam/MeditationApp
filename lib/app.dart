import 'package:flutter/material.dart';
import 'package:meditation_app/ui/core/theme/app_theme.dart';
import 'package:meditation_app/ui/features/home/view_models/home_view_model.dart';
import 'package:meditation_app/ui/features/home/views/home_screen.dart';
import 'package:meditation_app/ui/features/settings/view_models/settings_view_model.dart';
import 'package:meditation_app/ui/features/settings/views/settings_screen.dart';
import 'package:meditation_app/ui/features/timer/view_models/timer_view_model.dart';
import 'package:meditation_app/ui/features/timer/views/timer_screen.dart';

/// Root widget of the Meditation App that reacts immediately to theme updates.
class MeditationApp extends StatelessWidget {
  /// Creates a [MeditationApp] wired with the required feature ViewModels.
  const MeditationApp({
    super.key,
    required this.settingsViewModel,
    required this.homeViewModel,
    required this.timerViewModel,
    this.initialTabIndex = 0,
  });

  /// ViewModel governing light/dark theme mode and session preferences.
  final SettingsViewModel settingsViewModel;

  /// ViewModel governing the meditation session catalog and statistics.
  final HomeViewModel homeViewModel;

  /// ViewModel governing the active meditation countdown timer.
  final TimerViewModel timerViewModel;

  /// Initial navigation destination index when the app opens.
  final int initialTabIndex;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Serene Meditation',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsViewModel.themeMode,
          home: AppShell(
            settingsViewModel: settingsViewModel,
            homeViewModel: homeViewModel,
            timerViewModel: timerViewModel,
            initialTabIndex: initialTabIndex,
          ),
        );
      },
    );
  }
}

/// Top-level navigation scaffold hosting Meditate, Timer, and Settings tabs.
class AppShell extends StatefulWidget {
  /// Creates an [AppShell] hosting the primary app destinations.
  const AppShell({
    super.key,
    required this.settingsViewModel,
    required this.homeViewModel,
    required this.timerViewModel,
    this.initialTabIndex = 0,
  });

  /// ViewModel passed to [SettingsScreen] and [TimerScreen].
  final SettingsViewModel settingsViewModel;

  /// ViewModel passed to [HomeScreen].
  final HomeViewModel homeViewModel;

  /// ViewModel passed to [TimerScreen].
  final TimerViewModel timerViewModel;

  /// Starting tab index (`0` = Meditate, `1` = Timer, `2` = Settings).
  final int initialTabIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;
  late final FocusNode _timerHeadingFocusNode;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, 2);
    _timerHeadingFocusNode = FocusNode(debugLabel: 'TimerHeading');
  }

  @override
  void dispose() {
    _timerHeadingFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            viewModel: widget.homeViewModel,
            onStartSession: (session) {
              widget.timerViewModel.loadSession(session);
              setState(() {
                _selectedIndex = 1;
              });
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _timerHeadingFocusNode.requestFocus();
                }
              });
            },
          ),
          TimerScreen(
            viewModel: widget.timerViewModel,
            settingsViewModel: widget.settingsViewModel,
            headingFocusNode: _timerHeadingFocusNode,
          ),
          SettingsScreen(viewModel: widget.settingsViewModel),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        animationDuration: disableAnimations ? Duration.zero : null,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.self_improvement_outlined),
            selectedIcon: Icon(Icons.self_improvement_rounded),
            label: 'Meditate',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded),
            label: 'Timer',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

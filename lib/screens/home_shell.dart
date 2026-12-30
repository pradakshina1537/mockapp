import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/screens/explore_screen.dart';
import 'package:mockapp/screens/progress_screen.dart';
import 'package:mockapp/screens/quiz_setup_screen.dart';
import 'package:mockapp/screens/saved_settings_screen.dart';
import 'package:mockapp/screens/scoreboard_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/widgets/heritage_avatar_badge.dart';
import 'package:mockapp/widgets/heritage_logo.dart';

/// Primary authenticated application shell with a 5-destination Material 3
/// [NavigationBar] (Explore, Quiz, Scores, Progress, Saved) preserving tab
/// state via [IndexedStack].
class HomeShell extends StatefulWidget {
  /// Creates [HomeShell].
  const HomeShell({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) {
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (BuildContext context, Widget? child) {
        final LearnerProfile? profile = widget.appState.activeProfile;

        return Scaffold(
          appBar: AppBar(
            title: const HeritageLogo.header(title: 'mockapp'),
            actions: <Widget>[
              if (profile != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Chip(
                    avatar: HeritageAvatarBadge(
                      avatar: profile.avatar,
                      radius: 12,
                    ),
                    label: Text(profile.displayName),
                  ),
                ),
              IconButton(
                tooltip:
                    isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
                onPressed: () => widget.appState.setThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                ),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Switch Profile / Sign Out',
                onPressed: widget.appState.logout,
                icon: const Icon(Icons.logout_outlined),
              ),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: <Widget>[
              ExploreScreen(
                appState: widget.appState,
                onOpenSavedTab: () => _selectTab(4),
                onStartTopicQuiz: (_) => _selectTab(1),
              ),
              QuizSetupScreen(appState: widget.appState),
              ScoreboardScreen(appState: widget.appState),
              ProgressScreen(
                appState: widget.appState,
                onSelectRegion: (String region) {
                  widget.appState.setRegionFilter(region);
                  _selectTab(0);
                },
              ),
              SavedSettingsScreen(appState: widget.appState),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _selectTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.quiz_outlined),
                selectedIcon: Icon(Icons.quiz),
                label: 'Quiz',
              ),
              NavigationDestination(
                icon: Icon(Icons.leaderboard_outlined),
                selectedIcon: Icon(Icons.leaderboard),
                label: 'Scores',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: 'Saved',
              ),
            ],
          ),
        );
      },
    );
  }
}

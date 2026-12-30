import 'package:material_ui/material_ui.dart';
import 'package:mockapp/screens/home_shell.dart';
import 'package:mockapp/screens/login_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/app_theme.dart';

/// Backward-compatible alias for [HeritageQuizApp].
typedef MockApp = HeritageQuizApp;

/// Root widget for Mindora, reactively switching between [LoginScreen] and
/// [HomeShell] while applying the active Material 3 [ThemeMode].
class HeritageQuizApp extends StatelessWidget {
  /// Creates the root [HeritageQuizApp].
  const HeritageQuizApp({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'Mindora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appState.themeMode,
          home: appState.isSignedIn
              ? HomeShell(appState: appState)
              : LoginScreen(appState: appState),
        );
      },
    );
  }
}

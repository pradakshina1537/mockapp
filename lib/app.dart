import 'package:material_ui/material_ui.dart';
import 'package:mockapp/screens/home_shell.dart';
import 'package:mockapp/screens/login_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/app_theme.dart';

/// Root widget for MockApp, wired to Material 3 light/dark themes and
/// [AppState]-managed authentication and navigation.
class MockApp extends StatelessWidget {
  /// Creates the root [MockApp].
  const MockApp({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'mockapp',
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

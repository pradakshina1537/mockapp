import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and notifies listeners of the active [ThemeMode] using
/// [SharedPreferences].
class ThemeController extends ChangeNotifier {
  /// Creates a [ThemeController] backed by an existing [SharedPreferences]
  /// instance.
  ThemeController(this._prefs) : _themeMode = _readThemeMode(_prefs);

  /// Storage key used in [SharedPreferences].
  static const String themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;
  ThemeMode _themeMode;

  /// Currently active [ThemeMode].
  ThemeMode get themeMode => _themeMode;

  /// Loads [SharedPreferences] and returns an initialized [ThemeController].
  static Future<ThemeController> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return ThemeController(prefs);
  }

  static ThemeMode _readThemeMode(SharedPreferences prefs) {
    final String? stored = prefs.getString(themeModeKey);
    return ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  /// Updates [themeMode] and persists the selection.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(themeModeKey, mode.name);
  }

  /// Toggles between [ThemeMode.light] and [ThemeMode.dark] relative to
  /// [platformBrightness] when currently following the system theme.
  Future<void> toggleDarkLight(Brightness platformBrightness) {
    final bool currentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system && platformBrightness == Brightness.dark);
    return setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}

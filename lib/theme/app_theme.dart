import 'package:material_ui/material_ui.dart';
import 'package:mockapp/theme/app_colors.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Material 3 light and dark themes for MockApp.
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.terracottaLight,
    onPrimary: AppColors.onTerracottaLight,
    primaryContainer: AppColors.terracottaContainerLight,
    onPrimaryContainer: AppColors.onTerracottaContainerLight,
    secondary: AppColors.deepSlateLight,
    onSecondary: AppColors.onDeepSlateLight,
    secondaryContainer: AppColors.deepSlateContainerLight,
    onSecondaryContainer: AppColors.onDeepSlateContainerLight,
    tertiary: AppColors.antiqueGoldLight,
    onTertiary: AppColors.onAntiqueGoldLight,
    tertiaryContainer: AppColors.antiqueGoldContainerLight,
    onTertiaryContainer: AppColors.onAntiqueGoldContainerLight,
    error: AppColors.heritageErrorLight,
    onError: AppColors.onHeritageErrorLight,
    errorContainer: AppColors.heritageErrorContainerLight,
    onErrorContainer: AppColors.onHeritageErrorContainerLight,
    surface: AppColors.parchmentSurface,
    onSurface: AppColors.parchmentOnSurface,
    surfaceContainerLowest: AppColors.parchmentContainerLowest,
    surfaceContainerLow: AppColors.parchmentContainerLow,
    surfaceContainer: AppColors.parchmentContainer,
    surfaceContainerHigh: AppColors.parchmentContainerHigh,
    surfaceContainerHighest: AppColors.parchmentContainerHighest,
    onSurfaceVariant: AppColors.parchmentOnSurfaceVariant,
    outline: AppColors.parchmentOutline,
    outlineVariant: AppColors.parchmentOutlineVariant,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.charcoalContainer,
    onInverseSurface: AppColors.charcoalOnSurface,
    inversePrimary: AppColors.terracottaDark,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.terracottaDark,
    onPrimary: AppColors.onTerracottaDark,
    primaryContainer: AppColors.terracottaContainerDark,
    onPrimaryContainer: AppColors.onTerracottaContainerDark,
    secondary: AppColors.deepSlateDark,
    onSecondary: AppColors.onDeepSlateDark,
    secondaryContainer: AppColors.deepSlateContainerDark,
    onSecondaryContainer: AppColors.onDeepSlateContainerDark,
    tertiary: AppColors.antiqueGoldDark,
    onTertiary: AppColors.onAntiqueGoldDark,
    tertiaryContainer: AppColors.antiqueGoldContainerDark,
    onTertiaryContainer: AppColors.onAntiqueGoldContainerDark,
    error: AppColors.heritageErrorDark,
    onError: AppColors.onHeritageErrorDark,
    errorContainer: AppColors.heritageErrorContainerDark,
    onErrorContainer: AppColors.onHeritageErrorContainerDark,
    surface: AppColors.charcoalSurface,
    onSurface: AppColors.charcoalOnSurface,
    surfaceContainerLowest: AppColors.charcoalContainerLowest,
    surfaceContainerLow: AppColors.charcoalContainerLow,
    surfaceContainer: AppColors.charcoalContainer,
    surfaceContainerHigh: AppColors.charcoalContainerHigh,
    surfaceContainerHighest: AppColors.charcoalContainerHighest,
    onSurfaceVariant: AppColors.charcoalOnSurfaceVariant,
    outline: AppColors.charcoalOutline,
    outlineVariant: AppColors.charcoalOutlineVariant,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.parchmentContainer,
    onInverseSurface: AppColors.parchmentOnSurface,
    inversePrimary: AppColors.terracottaLight,
  );

  /// Material 3 light theme with Parchment surfaces.
  static ThemeData get lightTheme => _buildTheme(
        colorScheme: _lightColorScheme,
        feedback: HeritageFeedback.light,
      );

  /// Material 3 dark theme with Charcoal surfaces.
  static ThemeData get darkTheme => _buildTheme(
        colorScheme: _darkColorScheme,
        feedback: HeritageFeedback.dark,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required HeritageFeedback feedback,
  }) {
    final BorderRadius cardRadius = BorderRadius.circular(16);
    final BorderRadius controlRadius = BorderRadius.circular(12);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: <ThemeExtension<dynamic>>[feedback],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.secondary,
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }
}

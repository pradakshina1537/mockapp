import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/app.dart';
import 'package:mockapp/theme/app_colors.dart';
import 'package:mockapp/theme/app_theme.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppTheme and HeritageFeedback', () {
    test('configures Material 3 light theme with Terracotta, Deep Slate, Antique Gold, and Parchment', () {
      final ThemeData theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.terracottaLight);
      expect(theme.colorScheme.secondary, AppColors.deepSlateLight);
      expect(theme.colorScheme.tertiary, AppColors.antiqueGoldLight);
      expect(theme.colorScheme.surface, AppColors.parchmentSurface);
      expect(theme.extension<HeritageFeedback>(), HeritageFeedback.light);
    });

    test('configures Material 3 dark theme with Charcoal surface and dark HeritageFeedback', () {
      final ThemeData theme = AppTheme.darkTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.terracottaDark);
      expect(theme.colorScheme.secondary, AppColors.deepSlateDark);
      expect(theme.colorScheme.tertiary, AppColors.antiqueGoldDark);
      expect(theme.colorScheme.surface, AppColors.charcoalSurface);
      expect(theme.extension<HeritageFeedback>(), HeritageFeedback.dark);
    });

    test('HeritageFeedback lerp interpolates between light and dark', () {
      final HeritageFeedback mid = HeritageFeedback.light.lerp(HeritageFeedback.dark, 0.5);
      expect(
        mid.success,
        Color.lerp(AppColors.heritageSuccessLight, AppColors.heritageSuccessDark, 0.5),
      );
      expect(
        mid.warning,
        Color.lerp(AppColors.heritageWarningLight, AppColors.heritageWarningDark, 0.5),
      );
    });
  });

  group('ThemeController persistence', () {
    test('restores and persists ThemeMode via SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        ThemeController.themeModeKey: ThemeMode.dark.name,
      });
      final ThemeController controller = await ThemeController.load();
      expect(controller.themeMode, ThemeMode.dark);

      await controller.setThemeMode(ThemeMode.light);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(controller.themeMode, ThemeMode.light);
      expect(prefs.getString(ThemeController.themeModeKey), ThemeMode.light.name);
    });
  });

  testWidgets('MockApp switches and persists theme mode from UI', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ThemeController controller = await ThemeController.load();

    await tester.pumpWidget(MockApp(themeController: controller));
    expect(find.text('Terracotta'), findsOneWidget);
    expect(find.text('Deep Slate'), findsOneWidget);
    expect(find.text('Antique Gold'), findsOneWidget);
    expect(find.text('Heritage Feedback'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
    expect(find.text('Charcoal'), findsOneWidget);
  });
}

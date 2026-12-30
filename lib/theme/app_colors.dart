import 'package:material_ui/material_ui.dart';

/// Core color tokens for the MockApp Material 3 theme system.
///
/// Built around Terracotta, Deep Slate, Antique Gold, Parchment (light) and
/// Charcoal (dark) surfaces, and semantic HeritageFeedback colors.
abstract final class AppColors {
  // Terracotta (Primary)
  static const Color terracottaLight = Color(0xFFB8523A);
  static const Color onTerracottaLight = Color(0xFFFFFFFF);
  static const Color terracottaContainerLight = Color(0xFFF6DCD5);
  static const Color onTerracottaContainerLight = Color(0xFF411106);

  static const Color terracottaDark = Color(0xFFE68A73);
  static const Color onTerracottaDark = Color(0xFF4E1608);
  static const Color terracottaContainerDark = Color(0xFF8C3A26);
  static const Color onTerracottaContainerDark = Color(0xFFFFDAD1);

  // Deep Slate (Secondary)
  static const Color deepSlateLight = Color(0xFF2F4554);
  static const Color onDeepSlateLight = Color(0xFFFFFFFF);
  static const Color deepSlateContainerLight = Color(0xFFD5E4EE);
  static const Color onDeepSlateContainerLight = Color(0xFF10222E);

  static const Color deepSlateDark = Color(0xFFA9C3D4);
  static const Color onDeepSlateDark = Color(0xFF132836);
  static const Color deepSlateContainerDark = Color(0xFF273C4A);
  static const Color onDeepSlateContainerDark = Color(0xFFD5E4EE);

  // Antique Gold (Tertiary)
  static const Color antiqueGoldLight = Color(0xFFA67C2E);
  static const Color onAntiqueGoldLight = Color(0xFFFFFFFF);
  static const Color antiqueGoldContainerLight = Color(0xFFF6E7C1);
  static const Color onAntiqueGoldContainerLight = Color(0xFF332204);

  static const Color antiqueGoldDark = Color(0xFFD9B45B);
  static const Color onAntiqueGoldDark = Color(0xFF3D2900);
  static const Color antiqueGoldContainerDark = Color(0xFF6B4E14);
  static const Color onAntiqueGoldContainerDark = Color(0xFFF8E7BE);

  // Parchment Surfaces (Light)
  static const Color parchmentSurface = Color(0xFFF8F3E8);
  static const Color parchmentContainerLowest = Color(0xFFFDFBF6);
  static const Color parchmentContainerLow = Color(0xFFF3ECE0);
  static const Color parchmentContainer = Color(0xFFECE4D5);
  static const Color parchmentContainerHigh = Color(0xFFE4DBC9);
  static const Color parchmentContainerHighest = Color(0xFFDDD2BE);
  static const Color parchmentOnSurface = Color(0xFF1E2429);
  static const Color parchmentOnSurfaceVariant = Color(0xFF515B63);
  static const Color parchmentOutline = Color(0xFF837B6D);
  static const Color parchmentOutlineVariant = Color(0xFFD2C8B6);

  // Charcoal Surfaces (Dark)
  static const Color charcoalSurface = Color(0xFF16181B);
  static const Color charcoalContainerLowest = Color(0xFF101214);
  static const Color charcoalContainerLow = Color(0xFF1D2024);
  static const Color charcoalContainer = Color(0xFF23272C);
  static const Color charcoalContainerHigh = Color(0xFF2C3137);
  static const Color charcoalContainerHighest = Color(0xFF363C44);
  static const Color charcoalOnSurface = Color(0xFFEDE8DF);
  static const Color charcoalOnSurfaceVariant = Color(0xFFBDB6A9);
  static const Color charcoalOutline = Color(0xFF6F767E);
  static const Color charcoalOutlineVariant = Color(0xFF383E45);

  // Heritage Feedback — Light
  static const Color heritageSuccessLight = Color(0xFF2E6F4E);
  static const Color onHeritageSuccessLight = Color(0xFFFFFFFF);
  static const Color heritageSuccessContainerLight = Color(0xFFD8EDE0);
  static const Color onHeritageSuccessContainerLight = Color(0xFF0B3520);

  static const Color heritageWarningLight = Color(0xFFB26A18);
  static const Color onHeritageWarningLight = Color(0xFFFFFFFF);
  static const Color heritageWarningContainerLight = Color(0xFFFAEBCD);
  static const Color onHeritageWarningContainerLight = Color(0xFF3B2100);

  static const Color heritageInfoLight = Color(0xFF2D5D7B);
  static const Color onHeritageInfoLight = Color(0xFFFFFFFF);
  static const Color heritageInfoContainerLight = Color(0xFFD7E9F5);
  static const Color onHeritageInfoContainerLight = Color(0xFF0D2D40);

  static const Color heritageErrorLight = Color(0xFFA93226);
  static const Color onHeritageErrorLight = Color(0xFFFFFFFF);
  static const Color heritageErrorContainerLight = Color(0xFFF9DEDC);
  static const Color onHeritageErrorContainerLight = Color(0xFF410E0B);

  // Heritage Feedback — Dark
  static const Color heritageSuccessDark = Color(0xFF7BC49B);
  static const Color onHeritageSuccessDark = Color(0xFF0B3821);
  static const Color heritageSuccessContainerDark = Color(0xFF1D4D34);
  static const Color onHeritageSuccessContainerDark = Color(0xFFD8EDE0);

  static const Color heritageWarningDark = Color(0xFFE8B25D);
  static const Color onHeritageWarningDark = Color(0xFF3D2200);
  static const Color heritageWarningContainerDark = Color(0xFF62400A);
  static const Color onHeritageWarningContainerDark = Color(0xFFFAEBCD);

  static const Color heritageInfoDark = Color(0xFF89BDD9);
  static const Color onHeritageInfoDark = Color(0xFF0B2E42);
  static const Color heritageInfoContainerDark = Color(0xFF1E465E);
  static const Color onHeritageInfoContainerDark = Color(0xFFD7E9F5);

  static const Color heritageErrorDark = Color(0xFFEB8A7E);
  static const Color onHeritageErrorDark = Color(0xFF4D0F0A);
  static const Color heritageErrorContainerDark = Color(0xFF78221A);
  static const Color onHeritageErrorContainerDark = Color(0xFFF9DEDC);
}

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/theme/app_colors.dart';

/// Semantic feedback palette extension for Heritage-themed states.
@immutable
class HeritageFeedback extends ThemeExtension<HeritageFeedback> {
  /// Creates a [HeritageFeedback] color set.
  const HeritageFeedback({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
  });

  /// Positive / confirmation accent color.
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  /// Caution / attention accent color.
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Informational accent color.
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  /// Error / destructive accent color.
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;

  /// Light mode heritage feedback colors.
  static const HeritageFeedback light = HeritageFeedback(
    success: AppColors.heritageSuccessLight,
    onSuccess: AppColors.onHeritageSuccessLight,
    successContainer: AppColors.heritageSuccessContainerLight,
    onSuccessContainer: AppColors.onHeritageSuccessContainerLight,
    warning: AppColors.heritageWarningLight,
    onWarning: AppColors.onHeritageWarningLight,
    warningContainer: AppColors.heritageWarningContainerLight,
    onWarningContainer: AppColors.onHeritageWarningContainerLight,
    info: AppColors.heritageInfoLight,
    onInfo: AppColors.onHeritageInfoLight,
    infoContainer: AppColors.heritageInfoContainerLight,
    onInfoContainer: AppColors.onHeritageInfoContainerLight,
    error: AppColors.heritageErrorLight,
    onError: AppColors.onHeritageErrorLight,
    errorContainer: AppColors.heritageErrorContainerLight,
    onErrorContainer: AppColors.onHeritageErrorContainerLight,
  );

  /// Dark mode heritage feedback colors.
  static const HeritageFeedback dark = HeritageFeedback(
    success: AppColors.heritageSuccessDark,
    onSuccess: AppColors.onHeritageSuccessDark,
    successContainer: AppColors.heritageSuccessContainerDark,
    onSuccessContainer: AppColors.onHeritageSuccessContainerDark,
    warning: AppColors.heritageWarningDark,
    onWarning: AppColors.onHeritageWarningDark,
    warningContainer: AppColors.heritageWarningContainerDark,
    onWarningContainer: AppColors.onHeritageWarningContainerDark,
    info: AppColors.heritageInfoDark,
    onInfo: AppColors.onHeritageInfoDark,
    infoContainer: AppColors.heritageInfoContainerDark,
    onInfoContainer: AppColors.onHeritageInfoContainerDark,
    error: AppColors.heritageErrorDark,
    onError: AppColors.onHeritageErrorDark,
    errorContainer: AppColors.heritageErrorContainerDark,
    onErrorContainer: AppColors.onHeritageErrorContainerDark,
  );

  /// Resolves [HeritageFeedback] from the nearest [Theme], falling back to
  /// [light] or [dark] based on the theme brightness.
  static HeritageFeedback of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.extension<HeritageFeedback>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  HeritageFeedback copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
  }) {
    return HeritageFeedback(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
    );
  }

  @override
  HeritageFeedback lerp(covariant ThemeExtension<HeritageFeedback>? other, double t) {
    if (other is! HeritageFeedback) {
      return this;
    }
    return HeritageFeedback(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(onErrorContainer, other.onErrorContainer, t)!,
    );
  }
}

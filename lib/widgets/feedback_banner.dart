import 'package:material_ui/material_ui.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Outcome state displayed by [FeedbackBanner].
enum QuizFeedbackStatus {
  correct,
  incorrect,
  timedOut,
}

/// Color-coded educational feedback banner adapting automatically to Material 3
/// light (Parchment) and dark (Charcoal) themes via [HeritageFeedback].
class FeedbackBanner extends StatelessWidget {
  /// Creates a [FeedbackBanner].
  const FeedbackBanner({
    required this.status,
    required this.explanation,
    this.correctAnswer,
    super.key,
  });

  /// Outcome status (`correct`, `incorrect`, or `timedOut`).
  final QuizFeedbackStatus status;

  /// Educational explanation displayed for the answered question.
  final String explanation;

  /// Optional correct option label shown when [status] is not [QuizFeedbackStatus.correct].
  final String? correctAnswer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    final (
      IconData icon,
      String heading,
      Color accent,
      Color container,
      Color onContainer,
    ) = switch (status) {
      QuizFeedbackStatus.correct => (
          Icons.check_circle_outline,
          'Correct!',
          feedback.success,
          feedback.successContainer,
          feedback.onSuccessContainer,
        ),
      QuizFeedbackStatus.incorrect => (
          Icons.cancel_outlined,
          'Incorrect',
          feedback.error,
          feedback.errorContainer,
          feedback.onErrorContainer,
        ),
      QuizFeedbackStatus.timedOut => (
          Icons.timer_off_outlined,
          'Timed Out',
          feedback.warning,
          feedback.warningContainer,
          feedback.onWarningContainer,
        ),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: accent),
                const SizedBox(width: 8),
                Text(
                  heading,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (status != QuizFeedbackStatus.correct &&
                correctAnswer != null &&
                correctAnswer!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                'Correct answer: $correctAnswer',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: onContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              explanation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: onContainer,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

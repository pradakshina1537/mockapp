import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/quiz_runner_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Displays quiz completion metrics: final score, accuracy percentage, XP
/// earned, elapsed duration, previous best comparison, expandable answer
/// review, and a button to retry missed questions.
class QuizResultsScreen extends StatelessWidget {
  /// Creates [QuizResultsScreen].
  const QuizResultsScreen({
    required this.appState,
    required this.questions,
    required this.answers,
    required this.summary,
    required this.mode,
    required this.elapsedSeconds,
    this.previousBestAccuracy,
    this.onRetryMissed,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Questions presented in the completed session.
  final List<QuizQuestion> questions;

  /// Answers recorded in the completed session.
  final List<QuizAnswer> answers;

  /// Computed score and XP summary.
  final QuizScoreSummary summary;

  /// Mode under which the session was run.
  final QuizMode mode;

  /// Total elapsed time in seconds.
  final int elapsedSeconds;

  /// Learner's highest accuracy across earlier attempts, or `null` if first run.
  final double? previousBestAccuracy;

  /// Optional callback when retrying missed questions.
  final VoidCallback? onRetryMissed;

  void _retryMissedQuestions(BuildContext context) {
    if (onRetryMissed != null) {
      onRetryMissed!();
      return;
    }
    final Set<String> missedIds = summary.mistakenQuestionIds.toSet();
    final List<QuizQuestion> missedPool = questions
        .where((QuizQuestion q) => missedIds.contains(q.id))
        .toList(growable: false);
    if (missedPool.isEmpty) {
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          appState: appState,
          questions: missedPool,
          mode: QuizMode.mistakeReview,
        ),
      ),
    );
  }

  String _comparisonText() {
    if (previousBestAccuracy == null) {
      return 'First recorded quiz baseline established.';
    }
    final int prevPct = (previousBestAccuracy! * 100).round();
    final int diff = summary.percentage - prevPct;
    if (diff > 0) {
      return 'New personal best! +$diff% above previous best ($prevPct%).';
    }
    if (diff == 0) {
      return 'Matched your personal best ($prevPct%).';
    }
    return 'Previous best: $prevPct% (${diff.abs()}% below best).';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final String durationText =
        appState.quizEngine.formatDuration(elapsedSeconds);
    final Map<String, QuizAnswer> answerByQuestionId = <String, QuizAnswer>{
      for (final QuizAnswer a in answers) a.questionId: a,
    };
    final bool hasMistakes = summary.mistakenQuestionIds.isNotEmpty;
    final bool beatBest =
        previousBestAccuracy == null || summary.accuracy > previousBestAccuracy!;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Final Score', style: theme.textTheme.labelLarge),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.correctCount} / ${summary.totalQuestions} (${summary.percentage}%)',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Chip(
                        backgroundColor: feedback.successContainer,
                        label: Text(
                          '+${summary.xpReward.totalXp} XP',
                          style: TextStyle(
                            color: feedback.onSuccessContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      Chip(
                        avatar: const Icon(Icons.stars_outlined, size: 16),
                        label: Text('${summary.pointsScore} pts'),
                      ),
                      Chip(
                        avatar: const Icon(Icons.timer_outlined, size: 16),
                        label: Text('Duration: $durationText'),
                      ),
                      Chip(
                        avatar: const Icon(Icons.local_fire_department, size: 16),
                        label: Text('Best Streak: ${summary.streaks.bestStreak}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: beatBest
                          ? feedback.successContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          beatBest ? Icons.trending_up : Icons.history,
                          color: beatBest ? feedback.success : scheme.secondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _comparisonText(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: beatBest
                                  ? feedback.onSuccessContainer
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'XP Breakdown: Base ${summary.xpReward.baseXp} • Difficulty ${summary.xpReward.difficultyBonusXp} • Streak ${summary.xpReward.streakBonusXp} • Accuracy ${summary.xpReward.accuracyBonusXp} • Mode ${summary.xpReward.modeBonusXp}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              if (hasMistakes) ...<Widget>[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _retryMissedQuestions(context),
                    icon: const Icon(Icons.replay),
                    label: Text(
                      'Retry Missed (${summary.mistakenQuestionIds.length})',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Setup'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Answer Review (${questions.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < questions.length; i++) ...<Widget>[
            Builder(
              builder: (BuildContext context) {
                final QuizQuestion q = questions[i];
                final QuizAnswer? ans = answerByQuestionId[q.id];
                final bool isCorrect = ans?.isCorrect ?? false;
                final int? selectedIdx = ans?.selectedOptionIndex;
                final String userChoice = selectedIdx != null &&
                        selectedIdx >= 0 &&
                        selectedIdx < q.options.length
                    ? q.options[selectedIdx]
                    : 'No answer (timed out)';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ExpansionTile(
                      leading: Icon(
                        isCorrect
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        color: isCorrect ? feedback.success : feedback.error,
                      ),
                      title: Text(
                        'Q${i + 1}. ${q.prompt}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        isCorrect
                            ? 'Answered: $userChoice'
                            : 'Your answer: $userChoice • Correct: ${q.correctAnswer}',
                        style: TextStyle(
                          color: isCorrect ? feedback.success : feedback.error,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      children: <Widget>[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            q.explanation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  /// Helper computing the highest prior accuracy across [attempts], or `null`
  /// if [attempts] is empty.
  static double? bestAccuracyFrom(List<QuizAttempt> attempts) {
    double? best;
    for (final QuizAttempt attempt in attempts) {
      if (attempt.totalQuestions == 0) {
        continue;
      }
      best = best == null
          ? attempt.accuracy
          : math.max(best, attempt.accuracy);
    }
    return best;
  }
}

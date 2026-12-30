import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/category_mastery_card.dart';
import 'package:mockapp/widgets/score_trend_chart.dart';

/// Displays summary metric cards, a [ScoreTrendChart] over the last 10
/// attempts, a [CategoryMasteryCard] breakdown, and recent quiz history.
class ProgressScreen extends StatelessWidget {
  /// Creates [ProgressScreen].
  const ProgressScreen({
    required this.appState,
    this.onSelectRegion,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Optional callback when tapping a [CategoryMasteryCard].
  final ValueChanged<String>? onSelectRegion;

  int _overallAccuracyPercent(List<QuizAttempt> attempts) {
    int totalQuestions = 0;
    int totalCorrect = 0;
    for (final QuizAttempt a in attempts) {
      totalQuestions += a.totalQuestions;
      totalCorrect += a.correctCount;
    }
    if (totalQuestions == 0) {
      return 0;
    }
    return ((totalCorrect / totalQuestions) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final List<CategoryMastery> masteries = appState.categoryMasteries;
        final List<QuizAttempt> recentHistory =
            appState.quizAttempts.reversed.take(10).toList(growable: false);
        final int overallAccuracy =
            _overallAccuracyPercent(appState.quizAttempts);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            // Summary Metric Cards
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                _MetricCard(
                  icon: Icons.bolt,
                  label: 'Total XP',
                  value: '${appState.xp}',
                  subtitle: appState.rankTitle,
                  accent: scheme.primary,
                ),
                _MetricCard(
                  icon: Icons.local_fire_department,
                  label: 'Streak',
                  value: '${appState.streak.currentStreak}d',
                  subtitle: 'Best: ${appState.streak.longestStreak}d',
                  accent: feedback.warning,
                ),
                _MetricCard(
                  icon: Icons.menu_book_outlined,
                  label: 'Studied',
                  value: '${appState.studiedTopics.length}/${heritageTopics.length}',
                  subtitle: 'Curated topics',
                  accent: scheme.secondary,
                ),
                _MetricCard(
                  icon: Icons.analytics_outlined,
                  label: 'Accuracy',
                  value: '$overallAccuracy%',
                  subtitle: '${appState.quizAttempts.length} quizzes',
                  accent: feedback.success,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // ScoreTrendChart for last 10 attempts
            ScoreTrendChart(
              attempts: appState.quizAttempts,
              maxPoints: 10,
            ),
            const SizedBox(height: 18),
            // CategoryMasteryCard breakdown
            Text('Category Mastery', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            ...masteries.map(
              (CategoryMastery m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CategoryMasteryCard(
                  mastery: m,
                  onTap: onSelectRegion == null
                      ? null
                      : () => onSelectRegion!(m.domain.region),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Recent Quiz History
            Text('Recent Quiz History', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            if (recentHistory.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No quiz attempts recorded yet.'),
                ),
              )
            else
              ...recentHistory.map((QuizAttempt attempt) {
                final int pct = (attempt.accuracy * 100).round();
                final String duration = appState.quizEngine
                    .formatDuration(attempt.elapsedSeconds);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: pct >= 70
                            ? feedback.successContainer
                            : feedback.warningContainer,
                        foregroundColor:
                            pct >= 70 ? feedback.success : feedback.warning,
                        child: Text('$pct%'),
                      ),
                      title: Text(
                        '${attempt.mode.name.toUpperCase()} • ${attempt.correctCount}/${attempt.totalQuestions} correct',
                      ),
                      subtitle: Text(
                        'Duration: $duration${attempt.difficulty != null ? ' • ${attempt.difficulty!.name}' : ''}',
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, size: 18, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

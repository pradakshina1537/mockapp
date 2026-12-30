import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/state/app_state.dart';

/// Quiz overview tab displaying available offline pools across Practice,
/// Timed, and Mistake Review modes.
class QuizTab extends StatelessWidget {
  /// Creates [QuizTab].
  const QuizTab({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final int mistakeCount = appState.mistakeIds.length;
        final String formattedTimer =
            appState.quizEngine.formatDurationCompact(appState.timerDurationSeconds);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text('Offline Quiz Modes', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              '${quizQuestions.length} offline questions ready across ${appState.availableRegions.length} heritage domains.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _ModeSummaryCard(
              icon: Icons.school_outlined,
              title: 'Practice Mode',
              subtitle: 'Untimed learning across easy, medium, and hard pools.',
              badgeText: '${quizQuestions.length} Qs',
              mode: QuizMode.practice,
            ),
            const SizedBox(height: 10),
            _ModeSummaryCard(
              icon: Icons.timer_outlined,
              title: 'Timed Challenge',
              subtitle: 'Default timer: $formattedTimer • +10 bonus XP.',
              badgeText: formattedTimer,
              mode: QuizMode.timed,
            ),
            const SizedBox(height: 10),
            _ModeSummaryCard(
              icon: Icons.replay_circle_filled_outlined,
              title: 'Mistake Review',
              subtitle: mistakeCount == 0
                  ? 'No missed questions pending review.'
                  : '$mistakeCount missed question(s) queued for mastery.',
              badgeText: '$mistakeCount Due',
              mode: QuizMode.mistakeReview,
            ),
            const SizedBox(height: 20),
            Text('Difficulty Pools', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: QuizDifficulty.values.map((QuizDifficulty diff) {
                final int count =
                    appState.quizEngine.buildQuestionPool(difficulty: diff).length;
                return Chip(
                  label: Text(
                    '${diff.name[0].toUpperCase()}${diff.name.substring(1)}: $count Qs',
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class _ModeSummaryCard extends StatelessWidget {
  const _ModeSummaryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.mode,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final QuizMode mode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Chip(label: Text(badgeText)),
      ),
    );
  }
}

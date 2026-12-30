import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/heritage_badge.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/scoreboard_entry.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/heritage_avatar_badge.dart';

/// Scoreboard screen featuring the learner XP & rank progress card, sortable
/// offline leaderboard (XP, Accuracy, Quizzes), top runs history, and badges grid.
class ScoreboardScreen extends StatefulWidget {
  /// Creates [ScoreboardScreen].
  const ScoreboardScreen({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen> {
  ScoreboardSortMode _sortMode = ScoreboardSortMode.score;

  List<QuizAttempt> _topRuns(List<QuizAttempt> attempts) {
    final List<QuizAttempt> completed = attempts
        .where((QuizAttempt a) => a.totalQuestions > 0)
        .toList();
    completed.sort((QuizAttempt a, QuizAttempt b) {
      final int accCmp = b.accuracy.compareTo(a.accuracy);
      if (accCmp != 0) {
        return accCmp;
      }
      final int correctCmp = b.correctCount.compareTo(a.correctCount);
      if (correctCmp != 0) {
        return correctCmp;
      }
      return a.elapsedSeconds.compareTo(b.elapsedSeconds);
    });
    return completed.take(5).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (BuildContext context, Widget? child) {
        final List<ScoreboardEntry> entries =
            widget.appState.benchmarkLeaderboard(sortMode: _sortMode);
        final int? userRank =
            widget.appState.activeUserBenchmarkRank(sortMode: _sortMode);
        final int? deltaPercent = widget.appState.improvementDeltaPercent;
        final List<QuizAttempt> topRuns = _topRuns(widget.appState.quizAttempts);
        final List<HeritageBadge> badges = widget.appState.allBadges;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            // Learner XP & Rank Progress Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.appState.rankTitle,
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              widget.appState.nextRankTitle == null
                                  ? 'Maximum rank achieved'
                                  : '${widget.appState.xpToNextRank} XP to ${widget.appState.nextRankTitle}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Chip(
                          avatar: const Icon(Icons.bolt, size: 16),
                          label: Text('${widget.appState.xp} XP'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: widget.appState.rankProgress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        Chip(
                          avatar: const Icon(
                            Icons.emoji_events_outlined,
                            size: 16,
                          ),
                          label: Text(
                            userRank == null
                                ? 'Not ranked yet'
                                : 'Rank: #$userRank',
                          ),
                        ),
                        if (deltaPercent != null)
                          Chip(
                            backgroundColor: deltaPercent >= 0
                                ? feedback.successContainer
                                : feedback.warningContainer,
                            label: Text(
                              'Delta: ${deltaPercent >= 0 ? '+$deltaPercent' : '$deltaPercent'}%',
                              style: TextStyle(
                                color: deltaPercent >= 0
                                    ? feedback.onSuccessContainer
                                    : feedback.onWarningContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Sortable Offline Leaderboard
            Text('Scholar Leaderboard', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            SegmentedButton<ScoreboardSortMode>(
              segments: const <ButtonSegment<ScoreboardSortMode>>[
                ButtonSegment<ScoreboardSortMode>(
                  value: ScoreboardSortMode.score,
                  label: Text('XP'),
                ),
                ButtonSegment<ScoreboardSortMode>(
                  value: ScoreboardSortMode.accuracy,
                  label: Text('Accuracy'),
                ),
                ButtonSegment<ScoreboardSortMode>(
                  value: ScoreboardSortMode.quizzes,
                  label: Text('Quizzes'),
                ),
              ],
              selected: <ScoreboardSortMode>{_sortMode},
              onSelectionChanged: (Set<ScoreboardSortMode> next) {
                setState(() => _sortMode = next.first);
              },
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < entries.length; i++) ...<Widget>[
              Builder(
                builder: (BuildContext context) {
                  final ScoreboardEntry entry = entries[i];
                  final bool isCurrentUser =
                      entry.learnerId == widget.appState.activeUserId;
                  final int accuracyPct = (entry.accuracy * 100).round();
                  final int quizCount =
                      widget.appState.quizCountForEntry(entry);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      color: isCurrentUser
                          ? scheme.primaryContainer.withValues(alpha: 0.45)
                          : null,
                      child: ListTile(
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            SizedBox(
                              width: 28,
                              child: Text(
                                '#${i + 1}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            HeritageAvatarBadge(
                              avatar: entry.avatar,
                              radius: 18,
                              selected: isCurrentUser,
                            ),
                          ],
                        ),
                        title: Text(
                          isCurrentUser
                              ? '${entry.displayName} (You)'
                              : entry.displayName,
                        ),
                        subtitle: Text(
                          '${widget.appState.isBenchmarkScholar(entry) ? 'Benchmark Scholar' : 'Local Learner'} • $accuracyPct% acc • $quizCount quizzes',
                        ),
                        trailing: Text(
                          '${entry.score} XP',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 18),
            // Top Runs History
            Text('Top Runs History', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            if (topRuns.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Complete a quiz to record your top runs.'),
                ),
              )
            else
              ...topRuns.map((QuizAttempt attempt) {
                final int pct = (attempt.accuracy * 100).round();
                final String duration = widget.appState.quizEngine
                    .formatDuration(attempt.elapsedSeconds);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: feedback.infoContainer,
                        foregroundColor: feedback.info,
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
            const SizedBox(height: 18),
            // Badges Grid
            Text(
              'Badges (${widget.appState.unlockedBadges.length}/${badges.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: badges.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (BuildContext context, int index) {
                final HeritageBadge badge = badges[index];
                final bool unlocked = badge.isUnlocked;
                return Card(
                  color: unlocked ? feedback.successContainer : null,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          unlocked
                              ? Icons.verified_outlined
                              : Icons.lock_outline,
                          color: unlocked
                              ? feedback.success
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          badge.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: unlocked
                                ? feedback.onSuccessContainer
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Text(
                            badge.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: unlocked
                                  ? feedback.onSuccessContainer
                                  : scheme.onSurfaceVariant,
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
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/scoreboard_entry.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/heritage_avatar_badge.dart';

/// Displays the offline benchmark scholar leaderboard with sort controls and
/// the active learner's improvement delta.
class ScoresTab extends StatefulWidget {
  /// Creates [ScoresTab].
  const ScoresTab({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  State<ScoresTab> createState() => _ScoresTabState();
}

class _ScoresTabState extends State<ScoresTab> {
  ScoreboardSortMode _sortMode = ScoreboardSortMode.score;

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

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Scholar Leaderboard',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        Chip(
                          avatar: const Icon(Icons.emoji_events_outlined, size: 16),
                          label: Text(
                            userRank == null
                                ? 'Unranked yet'
                                : 'Your Rank: #$userRank',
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
                    const SizedBox(height: 12),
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
                          value: ScoreboardSortMode.recent,
                          label: Text('Recent'),
                        ),
                      ],
                      selected: <ScoreboardSortMode>{_sortMode},
                      onSelectionChanged: (Set<ScoreboardSortMode> next) {
                        setState(() => _sortMode = next.first);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (int i = 0; i < entries.length; i++) ...<Widget>[
              Builder(
                builder: (BuildContext context) {
                  final ScoreboardEntry entry = entries[i];
                  final bool isCurrentUser =
                      entry.learnerId == widget.appState.activeUserId;
                  final int accuracyPct = (entry.accuracy * 100).round();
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
                          '${widget.appState.isBenchmarkScholar(entry) ? 'Benchmark Scholar' : 'Local Learner'} • $accuracyPct% accuracy',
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
          ],
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/models/heritage_badge.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/category_mastery_card.dart';
import 'package:mockapp/widgets/score_trend_chart.dart';

/// Displays rank title progression, daily streak, [ScoreTrendChart], domain
/// [CategoryMasteryCard] list across all 10 heritage categories, and badges.
class ProgressTab extends StatelessWidget {
  /// Creates [ProgressTab].
  const ProgressTab({
    required this.appState,
    this.onSelectRegion,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Optional callback when tapping a [CategoryMasteryCard].
  final ValueChanged<String>? onSelectRegion;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final List<CategoryMastery> masteries = appState.categoryMasteries;
        final List<HeritageBadge> badges = appState.allBadges;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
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
                              appState.rankTitle,
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              appState.nextRankTitle == null
                                  ? 'Maximum rank achieved'
                                  : '${appState.xpToNextRank} XP to ${appState.nextRankTitle}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Chip(
                          avatar: const Icon(Icons.bolt, size: 16),
                          label: Text('${appState.xp} XP'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: appState.rankProgress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: <Widget>[
                        Chip(
                          avatar: const Icon(Icons.local_fire_department, size: 16),
                          label: Text(
                            'Streak: ${appState.streak.currentStreak}d (Best ${appState.streak.longestStreak}d)',
                          ),
                        ),
                        Chip(
                          avatar: const Icon(Icons.menu_book_outlined, size: 16),
                          label: Text(
                            'Studied: ${appState.studiedTopics.length}/40',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ScoreTrendChart(attempts: appState.quizAttempts),
            const SizedBox(height: 18),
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
            Text(
              'Heritage Badges (${appState.unlockedBadges.length}/${badges.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: badges.map((HeritageBadge badge) {
                final bool unlocked = badge.isUnlocked;
                return SizedBox(
                  width: 168,
                  child: Card(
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
                          const SizedBox(height: 8),
                          Text(
                            badge.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: unlocked
                                  ? feedback.onSuccessContainer
                                  : scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            badge.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: unlocked
                                  ? feedback.onSuccessContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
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

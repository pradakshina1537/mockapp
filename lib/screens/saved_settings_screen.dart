import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/flashcards_screen.dart';
import 'package:mockapp/screens/quiz_runner_screen.dart';
import 'package:mockapp/screens/topic_detail_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/heritage_avatar_badge.dart';

/// Saved topics and application settings screen with active profile summary,
/// bookmarked topics list, mistake bank review launcher, flashcard study
/// access, ThemeMode switcher, timed seconds-per-question selector, switch
/// profile / sign out action, and reset-progress confirmation dialog.
class SavedSettingsScreen extends StatelessWidget {
  /// Creates [SavedSettingsScreen].
  const SavedSettingsScreen({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  static const List<int> _perQuestionOptions = <int>[15, 30, 45, 60, 90];

  void _launchMistakeReview(BuildContext context) {
    final List<QuizQuestion> mistakesPool = appState.quizEngine.buildQuestionPool(
      mistakeBankIds: appState.mistakeIds,
    );
    if (mistakesPool.isEmpty) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          appState: appState,
          questions: mistakesPool,
          mode: QuizMode.mistakeReview,
        ),
      ),
    );
  }

  void _launchFlashcards(
    BuildContext context,
    List<HeritageTopic> savedTopics,
  ) {
    final List<HeritageTopic> deck =
        savedTopics.isNotEmpty ? savedTopics : heritageTopics;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FlashcardsScreen(
          appState: appState,
          topics: deck,
          deckTitle:
              savedTopics.isNotEmpty ? 'Saved Flashcards' : 'All Flashcards',
        ),
      ),
    );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset Progress?'),
          content: const Text(
            'This clears your XP, streaks, studied topics, bookmarks, quiz history, and mistake bank for the active profile.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: feedback.error,
                foregroundColor: feedback.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await appState.resetActiveUserProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Learner progress has been reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final LearnerProfile? profile = appState.activeProfile;
        final List<HeritageTopic> savedTopics = heritageTopics
            .where((HeritageTopic t) => appState.bookmarks.contains(t.id))
            .toList(growable: false);
        final int mistakeCount = appState.mistakeIds.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            // Active Profile Summary
            if (profile != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      HeritageAvatarBadge(
                        avatar: profile.avatar,
                        radius: 26,
                        selected: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              profile.displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${appState.rankTitle} • ${appState.xp} XP',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                            Text(
                              profile.isGuest
                                  ? 'Guest mode session'
                                  : (profile.hasPin
                                      ? 'PIN-protected profile'
                                      : 'Registered profile'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            // Study Launchers: Mistake Bank Review & Flashcards
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: mistakeCount == 0
                        ? null
                        : () => _launchMistakeReview(context),
                    icon: const Icon(Icons.replay_circle_filled_outlined),
                    label: Text('Mistake Bank ($mistakeCount)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _launchFlashcards(context, savedTopics),
                    icon: const Icon(Icons.style_outlined),
                    label: const Text('Flashcards Study'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Bookmarked Topics List
            Text(
              'Bookmarked Topics (${savedTopics.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (savedTopics.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No bookmarked topics yet. Bookmark topics in Explore to review them here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...savedTopics.map(
                (HeritageTopic topic) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      title: Text(topic.title),
                      subtitle: Text('${topic.region} • ${topic.era}'),
                      trailing: IconButton(
                        tooltip: 'Remove Bookmark',
                        onPressed: () => appState.toggleBookmark(topic.id),
                        icon: Icon(Icons.bookmark, color: scheme.tertiary),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TopicDetailScreen(
                              appState: appState,
                              topic: topic,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            // Preferences & Settings
            Text('Preferences & Account', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Theme Mode', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 10),
                    SegmentedButton<ThemeMode>(
                      segments: const <ButtonSegment<ThemeMode>>[
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_outlined),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined),
                        ),
                      ],
                      selected: <ThemeMode>{appState.themeMode},
                      onSelectionChanged: (Set<ThemeMode> next) {
                        appState.setThemeMode(next.first);
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Timed Seconds Per Question (${appState.perQuestionSeconds}s)',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _perQuestionOptions.map((int seconds) {
                        return ChoiceChip(
                          label: Text('${seconds}s'),
                          selected: appState.perQuestionSeconds == seconds,
                          onSelected: (_) =>
                              appState.setPerQuestionSeconds(seconds),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: appState.logout,
                            icon: const Icon(Icons.switch_account_outlined),
                            label: const Text('Switch Profile / Sign Out'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmResetProgress(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: feedback.error,
                              side: BorderSide(color: feedback.error),
                            ),
                            icon: const Icon(Icons.delete_sweep_outlined),
                            label: const Text('Reset Progress'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/screens/flashcards_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/fact_example_tile.dart';

/// Displays a curated [HeritageTopic], its [FactExampleTile] learning cards,
/// bookmark toggle, and a thumb-friendly bottom action bar for studied marking,
/// flashcards, and topic quizzes.
class TopicDetailScreen extends StatelessWidget {
  /// Creates [TopicDetailScreen].
  const TopicDetailScreen({
    required this.appState,
    required this.topic,
    this.onStartTopicQuiz,
    super.key,
  });

  /// Application state managing bookmarks and studied state.
  final AppState appState;

  /// Topic displayed on this screen.
  final HeritageTopic topic;

  /// Optional callback invoked when the user chooses to quiz on this topic.
  final ValueChanged<HeritageTopic>? onStartTopicQuiz;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final int topicQuestionCount = questionsForTopic(topic.id).length;

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final bool isBookmarked = appState.bookmarks.contains(topic.id);
        final bool isStudied = appState.studiedTopics.contains(topic.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(topic.title),
            actions: <Widget>[
              IconButton(
                tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Topic',
                onPressed: () => appState.toggleBookmark(topic.id),
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? scheme.tertiary : null,
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isStudied
                          ? null
                          : () async {
                              await appState.markTopicStudied(topic.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Topic marked as studied.'),
                                  ),
                                );
                              }
                            },
                      icon: Icon(
                        isStudied ? Icons.check_circle : Icons.task_alt,
                      ),
                      label: Text(isStudied ? 'Studied' : 'Mark as Studied'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FlashcardsScreen(
                                  appState: appState,
                                  topics: <HeritageTopic>[topic],
                                  deckTitle: topic.title,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.style_outlined, size: 18),
                          label: const Text('Flashcards'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (onStartTopicQuiz != null) {
                              onStartTopicQuiz!(topic);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$topicQuestionCount offline quiz questions ready for ${topic.title}.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.quiz_outlined, size: 18),
                          label: Text('Quiz ($topicQuestionCount)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.public, size: 16),
                    label: Text(topic.region),
                  ),
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 16),
                    label: Text(topic.era),
                  ),
                  if (isStudied)
                    Chip(
                      backgroundColor: feedback.successContainer,
                      avatar: Icon(
                        Icons.check_circle,
                        size: 16,
                        color: feedback.success,
                      ),
                      label: Text(
                        'Studied',
                        style: TextStyle(color: feedback.onSuccessContainer),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(topic.summary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: topic.tags
                    .map((String tag) => Chip(label: Text('#$tag')))
                    .toList(),
              ),
              const SizedBox(height: 22),
              Text(
                'Structured Learning Facts (${topic.facts.length})',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < topic.facts.length; i++) ...<Widget>[
                FactExampleTile(fact: topic.facts[i], index: i + 1),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}

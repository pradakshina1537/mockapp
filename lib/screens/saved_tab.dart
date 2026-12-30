import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/screens/flashcards_screen.dart';
import 'package:mockapp/screens/topic_detail_screen.dart';
import 'package:mockapp/state/app_state.dart';

/// Displays bookmarked [HeritageTopic] items with quick navigation to
/// [TopicDetailScreen] and [FlashcardsScreen].
class SavedTab extends StatelessWidget {
  /// Creates [SavedTab].
  const SavedTab({required this.appState, super.key});

  /// Central application state.
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (BuildContext context, Widget? child) {
        final List<HeritageTopic> savedTopics = heritageTopics
            .where((HeritageTopic t) => appState.bookmarks.contains(t.id))
            .toList(growable: false);

        if (savedTopics.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.bookmark_border,
                    size: 48,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No saved heritage topics yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap the bookmark icon on any topic in Explore to save it for quick study.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Saved Topics (${savedTopics.length})',
                  style: theme.textTheme.titleMedium,
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FlashcardsScreen(
                          appState: appState,
                          topics: savedTopics,
                          deckTitle: 'Saved Deck',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Study Saved'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...savedTopics.map(
              (HeritageTopic topic) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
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
          ],
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/screens/flashcards_screen.dart';
import 'package:mockapp/screens/topic_detail_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Heritage discovery screen featuring live search across topics/facts/eras,
/// category filter chips, a daily spotlight card, a saved count pill, and a
/// flashcard deck launcher.
class ExploreScreen extends StatefulWidget {
  /// Creates [ExploreScreen].
  const ExploreScreen({
    required this.appState,
    this.onOpenSavedTab,
    this.onStartTopicQuiz,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Optional callback triggered when the user taps the Saved count pill.
  final VoidCallback? onOpenSavedTab;

  /// Optional callback triggered when the user chooses a topic quiz action.
  final ValueChanged<HeritageTopic>? onStartTopicQuiz;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.appState.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTopic(HeritageTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          appState: widget.appState,
          topic: topic,
          onStartTopicQuiz: widget.onStartTopicQuiz,
        ),
      ),
    );
  }

  void _launchFlashcards(List<HeritageTopic> topics, String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FlashcardsScreen(
          appState: widget.appState,
          topics: topics,
          deckTitle: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (BuildContext context, Widget? child) {
        final List<HeritageTopic> topics = widget.appState.filteredTopics;
        final HeritageTopic spotlight = widget.appState.primaryDailySpotlight;
        final int savedCount = widget.appState.bookmarks.length;
        final String? activeRegion = widget.appState.selectedRegion;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: <Widget>[
            Row(
              children: <Widget>[
                ActionChip(
                  avatar: Icon(
                    Icons.bookmark,
                    size: 16,
                    color: scheme.tertiary,
                  ),
                  label: Text('$savedCount Saved'),
                  onPressed: widget.onOpenSavedTab ??
                      () => widget.appState.setBookmarkedOnly(
                            !widget.appState.bookmarkedOnly,
                          ),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar: Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: feedback.success,
                  ),
                  label: Text(
                    '${widget.appState.studiedTopics.length}/${heritageTopics.length}',
                  ),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: topics.isEmpty
                      ? null
                      : () => _launchFlashcards(
                            topics,
                            activeRegion == null
                                ? 'Explore Flashcards'
                                : '$activeRegion Deck',
                          ),
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Flashcard Deck'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: widget.appState.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search topics, facts, or eras...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: widget.appState.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          widget.appState.setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: activeRegion == null,
                      onSelected: (_) => widget.appState.setRegionFilter(null),
                    ),
                  ),
                  ...heritageDomains.map((HeritageDomain domain) {
                    final bool selected = activeRegion == domain.region;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(domain.region),
                        selected: selected,
                        onSelected: (_) => widget.appState.setRegionFilter(
                          selected ? null : domain.region,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: scheme.primaryContainer.withValues(alpha: 0.48),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.auto_awesome,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'DAILY SPOTLIGHT',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          spotlight.region,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      spotlight.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      spotlight.era,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      spotlight.summary,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openTopic(spotlight),
                            icon: const Icon(Icons.menu_book_outlined, size: 18),
                            label: const Text('Read Spotlight'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _launchFlashcards(
                              <HeritageTopic>[spotlight],
                              spotlight.title,
                            ),
                            icon: const Icon(Icons.style_outlined, size: 18),
                            label: const Text('Quick Cards'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Curated Topics (${topics.length})',
                  style: theme.textTheme.titleMedium,
                ),
                if (activeRegion != null ||
                    widget.appState.searchQuery.isNotEmpty ||
                    widget.appState.bookmarkedOnly)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      widget.appState.clearTopicFilters();
                    },
                    child: const Text('Reset filters'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (topics.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.search_off,
                        size: 36,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      const Text('No heritage topics match your filter.'),
                    ],
                  ),
                ),
              )
            else
              ...topics.map((HeritageTopic topic) {
                final bool isBookmarked =
                    widget.appState.bookmarks.contains(topic.id);
                final bool isStudied =
                    widget.appState.studiedTopics.contains(topic.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              topic.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isStudied)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: feedback.success,
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SizedBox(height: 4),
                          Text(
                            '${topic.region} • ${topic.era}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            topic.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark',
                        onPressed: () =>
                            widget.appState.toggleBookmark(topic.id),
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: isBookmarked ? scheme.tertiary : null,
                        ),
                      ),
                      onTap: () => _openTopic(topic),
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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

class _FlashcardItem {
  const _FlashcardItem({
    required this.topic,
    required this.fact,
  });

  final HeritageTopic topic;
  final LearningFact fact;
}

/// Interactive spaced-repetition flashcard study screen featuring flippable
/// cards, "Got It" and "Review Again" controls, a live progress indicator,
/// and a +15 XP bonus upon deck completion.
class FlashcardsScreen extends StatefulWidget {
  /// Creates [FlashcardsScreen].
  const FlashcardsScreen({
    required this.appState,
    required this.topics,
    this.deckTitle = 'Heritage Flashcards',
    super.key,
  });

  /// Application state used to award +15 bonus XP on completion.
  final AppState appState;

  /// Topics whose [LearningFact] entries form the study deck.
  final List<HeritageTopic> topics;

  /// Title displayed in the [AppBar].
  final String deckTitle;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  late List<_FlashcardItem> _queue;
  late int _initialCardCount;
  int _masteredCount = 0;
  int _reviewPasses = 0;
  bool _isFlipped = false;
  bool _isCompleted = false;
  bool _bonusAwarded = false;

  @override
  void initState() {
    super.initState();
    _initDeck();
  }

  void _initDeck() {
    final List<_FlashcardItem> items = <_FlashcardItem>[];
    for (final HeritageTopic topic in widget.topics) {
      for (final LearningFact fact in topic.facts) {
        items.add(_FlashcardItem(topic: topic, fact: fact));
      }
    }
    _queue = items;
    _initialCardCount = items.length;
    _masteredCount = 0;
    _reviewPasses = 0;
    _isFlipped = false;
    _isCompleted = items.isEmpty;
    _bonusAwarded = false;
  }

  void _toggleFlip() {
    setState(() => _isFlipped = !_isFlipped);
  }

  Future<void> _handleGotIt() async {
    if (_queue.isEmpty || _isCompleted) {
      return;
    }
    _queue.removeAt(0);
    _masteredCount++;
    _isFlipped = false;

    if (_queue.isEmpty) {
      _isCompleted = true;
      if (!_bonusAwarded && _initialCardCount > 0) {
        _bonusAwarded = true;
        await widget.appState.completeFlashcardDeck();
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _handleReviewAgain() {
    if (_queue.isEmpty || _isCompleted) {
      return;
    }
    final _FlashcardItem current = _queue.removeAt(0);
    // Re-insert 2 positions ahead (or at the end) for spaced repetition.
    final int insertIndex = math.min(2, _queue.length);
    _queue.insert(insertIndex, current);
    _reviewPasses++;
    _isFlipped = false;
    setState(() {});
  }

  void _restartDeck() {
    setState(_initDeck);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    final double progress = _initialCardCount == 0
        ? 1.0
        : (_masteredCount / _initialCardCount).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckTitle),
        actions: <Widget>[
          if (_initialCardCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  label: Text('$_masteredCount / $_initialCardCount'),
                ),
              ),
            ),
        ],
      ),
      body: _initialCardCount == 0
          ? const Center(
              child: Text('No flashcards available for the selected topics.'),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Mastered $_masteredCount of $_initialCardCount',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Remaining: ${_queue.length} • Re-queued: $_reviewPasses',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _isCompleted
                        ? _DeckCompletedView(
                            masteredCount: _masteredCount,
                            reviewPasses: _reviewPasses,
                            bonusXp: AppState.flashcardDeckBonusXp,
                            feedback: feedback,
                            onRestart: _restartDeck,
                            onDone: () => Navigator.of(context).pop(),
                          )
                        : _FlippableStudyCard(
                            item: _queue.first,
                            isFlipped: _isFlipped,
                            onTap: _toggleFlip,
                          ),
                  ),
                  if (!_isCompleted) ...<Widget>[
                    const SizedBox(height: 16),
                    SafeArea(
                      top: false,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _handleReviewAgain,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                foregroundColor: feedback.warning,
                                side: BorderSide(color: feedback.warning),
                              ),
                              icon: const Icon(Icons.replay),
                              label: const Text('Review Again'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _handleGotIt,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                backgroundColor: feedback.success,
                                foregroundColor: feedback.onSuccess,
                              ),
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Got It'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _FlippableStudyCard extends StatelessWidget {
  const _FlippableStudyCard({
    required this.item,
    required this.isFlipped,
    required this.onTap,
  });

  final _FlashcardItem item;
  final bool isFlipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Card(
          key: ValueKey<String>('${item.fact.id}-$isFlipped'),
          color: isFlipped
              ? scheme.surfaceContainer
              : scheme.surfaceContainerLowest,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Chip(label: Text(item.topic.region)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.topic.title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (!isFlipped) ...<Widget>[
                  Text(
                    'KEY HERITAGE FACT',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.secondary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.fact.factText,
                    style: theme.textTheme.headlineSmall?.copyWith(height: 1.3),
                  ),
                ] else ...<Widget>[
                  Text(
                    'EXAMPLE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.tertiary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.fact.example,
                    style: theme.textTheme.titleMedium?.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'HISTORICAL CONTEXT',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.secondary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.fact.historicalContext,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isFlipped
                          ? 'Tap card to view fact front'
                          : 'Tap card to flip for example & context',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeckCompletedView extends StatelessWidget {
  const _DeckCompletedView({
    required this.masteredCount,
    required this.reviewPasses,
    required this.bonusXp,
    required this.feedback,
    required this.onRestart,
    required this.onDone,
  });

  final int masteredCount;
  final int reviewPasses;
  final int bonusXp;
  final HeritageFeedback feedback;
  final VoidCallback onRestart;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.workspace_premium, size: 56, color: feedback.success),
            const SizedBox(height: 14),
            Text('Deck Complete!', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: feedback.successContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '+$bonusXp Bonus XP Earned',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: feedback.onSuccessContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'You mastered $masteredCount flashcards ($reviewPasses spaced review passes).',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                OutlinedButton(
                  onPressed: onRestart,
                  child: const Text('Study Again'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: onDone,
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

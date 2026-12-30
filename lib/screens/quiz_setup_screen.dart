import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/quiz_runner_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Quiz configuration screen allowing learners to choose category or Mixed,
/// Practice / Timed / Mistake Review mode, difficulty level, and a user-
/// resizable question count.
class QuizSetupScreen extends StatefulWidget {
  /// Creates [QuizSetupScreen].
  const QuizSetupScreen({
    required this.appState,
    this.initialRegion,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Optional preselected category region.
  final String? initialRegion;

  @override
  State<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends State<QuizSetupScreen> {
  String? _selectedRegion;
  QuizMode _selectedMode = QuizMode.practice;
  QuizDifficulty? _selectedDifficulty;
  int _questionCount = 10;

  @override
  void initState() {
    super.initState();
    _selectedRegion = widget.initialRegion;
  }

  List<QuizQuestion> _matchingPool() {
    return widget.appState.quizEngine.buildQuestionPool(
      categoryRegion: _selectedRegion,
      difficulty: _selectedDifficulty,
      mistakeBankIds: _selectedMode == QuizMode.mistakeReview
          ? widget.appState.mistakeIds
          : null,
    );
  }

  void _startQuiz(List<QuizQuestion> matchingPool) {
    if (matchingPool.isEmpty) {
      return;
    }
    final int clampedCount = math.min(_questionCount, matchingPool.length);
    final List<QuizQuestion> sessionPool =
        widget.appState.quizEngine.buildQuestionPool(
      categoryRegion: _selectedRegion,
      difficulty: _selectedDifficulty,
      mistakeBankIds: _selectedMode == QuizMode.mistakeReview
          ? widget.appState.mistakeIds
          : null,
      shuffle: true,
      limit: clampedCount,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          appState: widget.appState,
          questions: sessionPool,
          mode: _selectedMode,
          difficulty: _selectedDifficulty,
          perQuestionSeconds: _selectedMode == QuizMode.timed
              ? widget.appState.perQuestionSeconds
              : null,
          totalTimeLimitSeconds: _selectedMode == QuizMode.timed
              ? widget.appState.timerDurationSeconds
              : null,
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
        final List<QuizQuestion> matchingPool = _matchingPool();
        final int maxQuestions = matchingPool.length;
        final int effectiveCount = maxQuestions == 0
            ? 0
            : _questionCount.clamp(1, maxQuestions);

        return Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text('Configure Quiz', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Pick a category, mode, difficulty, and custom question count.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Quiz Mode', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<QuizMode>(
                    segments: <ButtonSegment<QuizMode>>[
                      const ButtonSegment<QuizMode>(
                        value: QuizMode.practice,
                        label: Text('Practice'),
                        icon: Icon(Icons.school_outlined),
                      ),
                      const ButtonSegment<QuizMode>(
                        value: QuizMode.timed,
                        label: Text('Timed'),
                        icon: Icon(Icons.timer_outlined),
                      ),
                      ButtonSegment<QuizMode>(
                        value: QuizMode.mistakeReview,
                        label: Text(
                          'Mistakes (${widget.appState.mistakeIds.length})',
                        ),
                        icon: const Icon(Icons.replay_outlined),
                      ),
                    ],
                    selected: <QuizMode>{_selectedMode},
                    onSelectionChanged: (Set<QuizMode> next) {
                      setState(() => _selectedMode = next.first);
                    },
                  ),
                  if (_selectedMode == QuizMode.timed) ...<Widget>[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Timer Duration: ${widget.appState.quizEngine.formatDurationCompact(widget.appState.timerDurationSeconds)}',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children:
                                  <int>[120, 180, 300, 420].map((int secs) {
                                return ChoiceChip(
                                  label: Text(
                                    widget.appState.quizEngine
                                        .formatDurationCompact(secs),
                                  ),
                                  selected:
                                      widget.appState.timerDurationSeconds ==
                                          secs,
                                  onSelected: (_) => widget.appState
                                      .setTimerDurationSeconds(secs),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text('Category', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Mixed'),
                        selected: _selectedRegion == null,
                        onSelected: (_) =>
                            setState(() => _selectedRegion = null),
                      ),
                      ...heritageDomains.map((HeritageDomain domain) {
                        final bool selected = _selectedRegion == domain.region;
                        return ChoiceChip(
                          label: Text(domain.region),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedRegion =
                                  selected ? null : domain.region;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Difficulty', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Mixed'),
                        selected: _selectedDifficulty == null,
                        onSelected: (_) =>
                            setState(() => _selectedDifficulty = null),
                      ),
                      ...QuizDifficulty.values.map((QuizDifficulty diff) {
                        final bool selected = _selectedDifficulty == diff;
                        final String label =
                            '${diff.name[0].toUpperCase()}${diff.name.substring(1)}';
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedDifficulty = selected ? null : diff;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Questions Count',
                                style: theme.textTheme.titleSmall,
                              ),
                              Chip(
                                label: Text(
                                  maxQuestions == 0
                                      ? '0 available'
                                      : '$effectiveCount of $maxQuestions',
                                ),
                              ),
                            ],
                          ),
                          if (maxQuestions > 1) ...<Widget>[
                            Row(
                              children: <Widget>[
                                IconButton(
                                  tooltip: 'Decrease question count',
                                  onPressed: effectiveCount > 1
                                      ? () => setState(
                                            () => _questionCount =
                                                effectiveCount - 1,
                                          )
                                      : null,
                                  icon:
                                      const Icon(Icons.remove_circle_outline),
                                ),
                                Expanded(
                                  child: Slider(
                                    min: 1,
                                    max: maxQuestions.toDouble(),
                                    divisions: maxQuestions - 1,
                                    value: effectiveCount.toDouble(),
                                    label: '$effectiveCount',
                                    onChanged: (double value) {
                                      setState(
                                        () => _questionCount = value.round(),
                                      );
                                    },
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Increase question count',
                                  onPressed: effectiveCount < maxQuestions
                                      ? () => setState(
                                            () => _questionCount =
                                                effectiveCount + 1,
                                          )
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ] else if (maxQuestions == 0) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(
                              _selectedMode == QuizMode.mistakeReview
                                  ? 'No missed questions in your mistake bank yet. Complete a Practice or Timed quiz first!'
                                  : 'No questions match the selected filters.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: feedback.warning,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: FilledButton.icon(
                onPressed:
                    maxQuestions == 0 ? null : () => _startQuiz(matchingPool),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  maxQuestions == 0
                      ? 'No Questions Available'
                      : 'Start Quiz ($effectiveCount Questions)',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

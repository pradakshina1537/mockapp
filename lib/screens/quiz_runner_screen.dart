import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/quiz_results_screen.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/feedback_banner.dart';

/// Interactive quiz execution screen with question progress bar, live answer
/// streak badge, optional countdown timer, fact clues toggle, and immediate
/// [FeedbackBanner] explanations.
class QuizRunnerScreen extends StatefulWidget {
  /// Creates [QuizRunnerScreen].
  const QuizRunnerScreen({
    required this.appState,
    required this.questions,
    required this.mode,
    this.difficulty,
    this.perQuestionSeconds,
    this.totalTimeLimitSeconds,
    super.key,
  });

  /// Central application state.
  final AppState appState;

  /// Questions to present in this session.
  final List<QuizQuestion> questions;

  /// Active quiz mode (`practice`, `timed`, or `mistakeReview`).
  final QuizMode mode;

  /// Optional difficulty filter label for the recorded attempt.
  final QuizDifficulty? difficulty;

  /// Optional per-question countdown seconds (overrides session countdown when set).
  final int? perQuestionSeconds;

  /// Optional total session countdown seconds (defaults from [AppState] in timed mode).
  final int? totalTimeLimitSeconds;

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  final List<QuizAnswer> _answers = <QuizAnswer>[];
  late final DateTime _startedAt;
  Timer? _timer;

  int _currentIndex = 0;
  int _liveStreak = 0;
  int? _selectedOptionIndex;
  QuizFeedbackStatus? _feedbackStatus;
  bool _showFactClue = false;
  int _elapsedSeconds = 0;
  int? _remainingSeconds;
  int _questionStartElapsed = 0;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now().toUtc();
    _initTimer();
  }

  void _initTimer() {
    final int? configuredLimit = widget.perQuestionSeconds ??
        widget.totalTimeLimitSeconds ??
        (widget.mode == QuizMode.timed
            ? widget.appState.timerDurationSeconds
            : null);

    if (configuredLimit == null || configuredLimit <= 0) {
      return;
    }

    _remainingSeconds = configuredLimit;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedSeconds++;
        if (_remainingSeconds != null && _feedbackStatus == null) {
          _remainingSeconds = _remainingSeconds! - 1;
          if (_remainingSeconds! <= 0) {
            _handleTimeExpired();
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  QuizQuestion get _currentQuestion => widget.questions[_currentIndex];

  void _selectOption(int optionIndex) {
    if (_feedbackStatus != null) {
      return;
    }
    final QuizQuestion q = _currentQuestion;
    final bool isCorrect = q.isCorrectSelection(optionIndex);
    final int spent = _elapsedSeconds - _questionStartElapsed;

    setState(() {
      _selectedOptionIndex = optionIndex;
      _feedbackStatus = isCorrect
          ? QuizFeedbackStatus.correct
          : QuizFeedbackStatus.incorrect;
      _liveStreak = isCorrect ? _liveStreak + 1 : 0;
      _answers.add(
        QuizAnswer(
          questionId: q.id,
          selectedOptionIndex: optionIndex,
          isCorrect: isCorrect,
          timeSpentSeconds: spent < 0 ? 0 : spent,
        ),
      );
    });
  }

  void _handleTimeExpired() {
    if (_feedbackStatus != null) {
      return;
    }
    final QuizQuestion q = _currentQuestion;
    final int spent = _elapsedSeconds - _questionStartElapsed;
    _selectedOptionIndex = null;
    _feedbackStatus = QuizFeedbackStatus.timedOut;
    _liveStreak = 0;
    _answers.add(
      QuizAnswer(
        questionId: q.id,
        selectedOptionIndex: null,
        isCorrect: false,
        timeSpentSeconds: spent < 0 ? 0 : spent,
      ),
    );
  }

  Future<void> _advanceOrFinish() async {
    if (_currentIndex + 1 < widget.questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _feedbackStatus = null;
        _showFactClue = false;
        _questionStartElapsed = _elapsedSeconds;
        if (widget.perQuestionSeconds != null) {
          _remainingSeconds = widget.perQuestionSeconds;
        }
      });
      return;
    }

    _timer?.cancel();
    final double? previousBest =
        QuizResultsScreen.bestAccuracyFrom(widget.appState.quizAttempts);
    final QuizScoreSummary summary =
        await widget.appState.recordCompletedQuiz(
      mode: widget.mode,
      questions: widget.questions,
      answers: List<QuizAnswer>.of(_answers),
      startedAt: _startedAt,
      difficulty: widget.difficulty,
      timeLimitSeconds: widget.perQuestionSeconds ??
          widget.totalTimeLimitSeconds ??
          (widget.mode == QuizMode.timed
              ? widget.appState.timerDurationSeconds
              : null),
      elapsedSeconds: _elapsedSeconds,
    );

    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultsScreen(
          appState: widget.appState,
          questions: widget.questions,
          answers: List<QuizAnswer>.of(_answers),
          summary: summary,
          mode: widget.mode,
          elapsedSeconds: _elapsedSeconds,
          previousBestAccuracy: previousBest,
        ),
      ),
    );
  }

  String _factClueFor(QuizQuestion question) {
    final HeritageTopic? topic = topicById(question.topicId);
    final List<LearningFact> facts = factsForTopic(question.topicId);
    LearningFact? matchedFact;
    if (question.factId != null) {
      for (final LearningFact f in facts) {
        if (f.id == question.factId) {
          matchedFact = f;
          break;
        }
      }
    }
    matchedFact ??= facts.isNotEmpty ? facts.first : null;
    if (matchedFact != null) {
      return '${topic?.region ?? ''} (${topic?.era ?? ''}): ${matchedFact.historicalContext}';
    }
    return topic != null
        ? '${topic.region} • ${topic.era}: ${topic.summary}'
        : 'Review the regional heritage context carefully.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(
          child: Text('No questions available for this configuration.'),
        ),
      );
    }

    final QuizQuestion question = _currentQuestion;
    final int total = widget.questions.length;
    final double progress = (_currentIndex + 1) / total;
    final bool isLast = _currentIndex + 1 == total;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentIndex + 1} of $total'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              avatar: Icon(
                Icons.local_fire_department,
                size: 16,
                color: _liveStreak > 0 ? feedback.warning : scheme.onSurfaceVariant,
              ),
              label: Text('Streak $_liveStreak'),
            ),
          ),
          if (_remainingSeconds != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: _remainingSeconds! <= 15
                      ? feedback.error
                      : scheme.primary,
                ),
                label: Text(
                  appStateTimerText(_remainingSeconds!),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _feedbackStatus == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: FilledButton.icon(
                  onPressed: _advanceOrFinish,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(
                    isLast ? Icons.flag_outlined : Icons.arrow_forward,
                  ),
                  label: Text(isLast ? 'View Results' : 'Next Question'),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Chip(label: Text(question.difficulty.name.toUpperCase())),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  question.type == QuizQuestionType.trueFalse
                      ? 'True / False'
                      : 'Multiple Choice',
                ),
              ),
              const Spacer(),
              FilterChip(
                selected: _showFactClue,
                avatar: const Icon(Icons.lightbulb_outline, size: 16),
                label: const Text('Fact Clue'),
                onSelected: (bool value) {
                  setState(() => _showFactClue = value);
                },
              ),
            ],
          ),
          if (_showFactClue) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: feedback.infoContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: feedback.info.withValues(alpha: 0.45)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.info_outline, size: 18, color: feedback.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _factClueFor(question),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: feedback.onInfoContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            question.prompt,
            style: theme.textTheme.titleLarge?.copyWith(height: 1.3),
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < question.options.length; i++) ...<Widget>[
            _OptionCard(
              label: question.options[i],
              isSelected: _selectedOptionIndex == i,
              isCorrectOption: i == question.correctOptionIndex,
              isLocked: _feedbackStatus != null,
              feedback: feedback,
              onTap: () => _selectOption(i),
            ),
            const SizedBox(height: 10),
          ],
          if (_feedbackStatus != null) ...<Widget>[
            const SizedBox(height: 8),
            FeedbackBanner(
              status: _feedbackStatus!,
              explanation: question.explanation,
              correctAnswer: question.correctAnswer,
            ),
          ],
        ],
      ),
    );
  }

  String appStateTimerText(int seconds) =>
      widget.appState.quizEngine.formatDuration(seconds);
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.label,
    required this.isSelected,
    required this.isCorrectOption,
    required this.isLocked,
    required this.feedback,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrectOption;
  final bool isLocked;
  final HeritageFeedback feedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    Color? background;
    Color borderColor = scheme.outlineVariant;
    IconData leadingIcon = Icons.radio_button_unchecked;
    Color iconColor = scheme.onSurfaceVariant;

    if (isLocked) {
      if (isCorrectOption) {
        background = feedback.successContainer;
        borderColor = feedback.success;
        leadingIcon = Icons.check_circle_outline;
        iconColor = feedback.success;
      } else if (isSelected) {
        background = feedback.errorContainer;
        borderColor = feedback.error;
        leadingIcon = Icons.cancel_outlined;
        iconColor = feedback.error;
      }
    }

    return Card(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: isSelected ? 1.6 : 1),
      ),
      child: ListTile(
        leading: Icon(leadingIcon, color: iconColor),
        title: Text(label),
        onTap: isLocked ? null : onTap,
      ),
    );
  }
}

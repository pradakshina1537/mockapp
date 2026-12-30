import 'dart:math' as math;

import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';

/// Stateless quiz engine for filtering offline question pools, computing scores
/// and streaks, formatting durations, and calculating XP rewards.
class QuizEngine {
  /// Creates a [QuizEngine].
  const QuizEngine();

  static const int _baseXpPerCorrect = 10;
  static const Map<QuizDifficulty, int> _pointsByDifficulty =
      <QuizDifficulty, int>{
    QuizDifficulty.easy: 10,
    QuizDifficulty.medium: 15,
    QuizDifficulty.hard: 20,
  };
  static const Map<QuizDifficulty, int> _difficultyBonusXp =
      <QuizDifficulty, int>{
    QuizDifficulty.easy: 0,
    QuizDifficulty.medium: 5,
    QuizDifficulty.hard: 10,
  };

  /// Filters [sourcePool] (defaulting to the 84-question [quizQuestions] catalog)
  /// by optional [categoryRegion], [topicIds], [difficulty], [type], and
  /// [mistakeBankIds], with optional deterministic shuffling and [limit].
  List<QuizQuestion> buildQuestionPool({
    List<QuizQuestion>? sourcePool,
    String? categoryRegion,
    Iterable<String>? topicIds,
    QuizDifficulty? difficulty,
    QuizQuestionType? type,
    Iterable<String>? mistakeBankIds,
    bool shuffle = false,
    int? limit,
    math.Random? random,
  }) {
    final List<QuizQuestion> basePool = sourcePool ?? quizQuestions;
    final Set<String>? regionTopicIds = categoryRegion == null ||
            categoryRegion.trim().isEmpty
        ? null
        : topicsForRegion(categoryRegion)
            .map((HeritageTopic topic) => topic.id)
            .toSet();
    final Set<String>? topicFilter = topicIds?.toSet();
    final Set<String>? mistakeFilter = mistakeBankIds?.toSet();

    final List<QuizQuestion> filtered = basePool.where((QuizQuestion q) {
      if (regionTopicIds != null && !regionTopicIds.contains(q.topicId)) {
        return false;
      }
      if (topicFilter != null && !topicFilter.contains(q.topicId)) {
        return false;
      }
      if (difficulty != null && q.difficulty != difficulty) {
        return false;
      }
      if (type != null && q.type != type) {
        return false;
      }
      if (mistakeFilter != null && !mistakeFilter.contains(q.id)) {
        return false;
      }
      return true;
    }).toList();

    if (shuffle && filtered.length > 1) {
      filtered.shuffle(random ?? math.Random());
    }

    if (limit != null && limit >= 0 && limit < filtered.length) {
      return List<QuizQuestion>.unmodifiable(filtered.take(limit));
    }

    return List<QuizQuestion>.unmodifiable(filtered);
  }

  /// Computes current and best consecutive correct-answer streaks for [answers].
  QuizStreakMetrics computeAnswerStreaks(List<QuizAnswer> answers) {
    int current = 0;
    int best = 0;
    for (final QuizAnswer answer in answers) {
      if (answer.isCorrect) {
        current++;
        if (current > best) {
          best = current;
        }
      } else {
        current = 0;
      }
    }
    return QuizStreakMetrics(currentStreak: current, bestStreak: best);
  }

  /// Advances [current] daily [LearningStreak] for [activityDate].
  LearningStreak nextDailyStreak(
    LearningStreak current, {
    DateTime? activityDate,
  }) {
    return current.recordActivity(activityDate);
  }

  /// Computes detailed XP rewards for [answers] given [questionsById], [mode],
  /// and [streaks].
  XpRewardBreakdown computeXpReward({
    required List<QuizAnswer> answers,
    required Map<String, QuizQuestion> questionsById,
    required QuizMode mode,
    required QuizStreakMetrics streaks,
  }) {
    if (answers.isEmpty) {
      return XpRewardBreakdown.zero;
    }

    int correctCount = 0;
    int difficultyBonus = 0;

    for (final QuizAnswer answer in answers) {
      if (!answer.isCorrect) {
        continue;
      }
      correctCount++;
      final QuizDifficulty difficulty =
          questionsById[answer.questionId]?.difficulty ?? QuizDifficulty.medium;
      difficultyBonus += _difficultyBonusXp[difficulty] ?? 0;
    }

    if (correctCount == 0) {
      return XpRewardBreakdown.zero;
    }

    final int baseXp = correctCount * _baseXpPerCorrect;
    final int streakBonusXp =
        streaks.bestStreak >= 3 ? streaks.bestStreak * 2 : 0;

    final double accuracy = correctCount / answers.length;
    final int accuracyBonusXp;
    if (accuracy >= 1.0) {
      accuracyBonusXp = 25;
    } else if (accuracy >= 0.8) {
      accuracyBonusXp = 15;
    } else {
      accuracyBonusXp = 0;
    }

    final int modeBonusXp = switch (mode) {
      QuizMode.practice => 0,
      QuizMode.timed => 10,
      QuizMode.mistakeReview => 10,
    };

    return XpRewardBreakdown(
      baseXp: baseXp,
      difficultyBonusXp: difficultyBonus,
      streakBonusXp: streakBonusXp,
      accuracyBonusXp: accuracyBonusXp,
      modeBonusXp: modeBonusXp,
    );
  }

  /// Evaluates [answers] against [questions] in [mode], returning a complete
  /// [QuizScoreSummary] with points, accuracy, streaks, XP, and mistakes.
  QuizScoreSummary evaluateSession({
    required List<QuizAnswer> answers,
    required List<QuizQuestion> questions,
    required QuizMode mode,
  }) {
    final Map<String, QuizQuestion> questionsById = <String, QuizQuestion>{
      for (final QuizQuestion q in questions) q.id: q,
    };

    int correctCount = 0;
    int unansweredCount = 0;
    int pointsScore = 0;
    final List<String> mistakenIds = <String>[];

    for (final QuizAnswer answer in answers) {
      if (answer.selectedOptionIndex == null) {
        unansweredCount++;
      }
      if (answer.isCorrect) {
        correctCount++;
        final QuizDifficulty difficulty =
            questionsById[answer.questionId]?.difficulty ??
                QuizDifficulty.medium;
        pointsScore += _pointsByDifficulty[difficulty] ?? 15;
      } else {
        mistakenIds.add(answer.questionId);
      }
    }

    final int total = answers.length;
    final double accuracy = total == 0 ? 0.0 : correctCount / total;
    final QuizStreakMetrics streaks = computeAnswerStreaks(answers);
    final XpRewardBreakdown xpReward = computeXpReward(
      answers: answers,
      questionsById: questionsById,
      mode: mode,
      streaks: streaks,
    );

    return QuizScoreSummary(
      totalQuestions: total,
      correctCount: correctCount,
      incorrectCount: total - correctCount,
      unansweredCount: unansweredCount,
      pointsScore: pointsScore,
      accuracy: accuracy,
      streaks: streaks,
      xpReward: xpReward,
      mistakenQuestionIds: List<String>.unmodifiable(mistakenIds),
    );
  }

  /// Creates a completed [QuizAttempt] from session inputs.
  QuizAttempt buildAttempt({
    required String id,
    required QuizMode mode,
    required List<QuizQuestion> questions,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    QuizDifficulty? difficulty,
    int? timeLimitSeconds,
    int elapsedSeconds = 0,
  }) {
    final List<String> topicIds = questions
        .map((QuizQuestion q) => q.topicId)
        .toSet()
        .toList(growable: false);
    return QuizAttempt(
      id: id,
      mode: mode,
      difficulty: difficulty,
      topicIds: topicIds,
      answers: List<QuizAnswer>.unmodifiable(answers),
      startedAt: startedAt,
      completedAt: completedAt ?? startedAt.add(Duration(seconds: elapsedSeconds)),
      timeLimitSeconds: timeLimitSeconds,
      elapsedSeconds: elapsedSeconds < 0 ? 0 : elapsedSeconds,
    );
  }

  /// Formats [totalSeconds] as `MM:SS` (or `HH:MM:SS` when >= 1 hour).
  String formatDuration(int totalSeconds) {
    final int clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final int hours = clamped ~/ 3600;
    final int minutes = (clamped % 3600) ~/ 60;
    final int seconds = clamped % 60;

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  /// Formats a [Duration] as `MM:SS` or `HH:MM:SS`.
  String formatDurationValue(Duration duration) =>
      formatDuration(duration.inSeconds);

  /// Formats [totalSeconds] into a compact human-readable label (e.g., `4m 5s`).
  String formatDurationCompact(int totalSeconds) {
    final int clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final int hours = clamped ~/ 3600;
    final int minutes = (clamped % 3600) ~/ 60;
    final int seconds = clamped % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    if (minutes > 0) {
      return seconds > 0 ? '${minutes}m ${seconds}s' : '${minutes}m';
    }
    return '${seconds}s';
  }
}

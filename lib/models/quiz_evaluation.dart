import 'package:flutter/foundation.dart';

/// Answer-streak metrics within a single quiz session.
@immutable
class QuizStreakMetrics {
  /// Creates [QuizStreakMetrics].
  const QuizStreakMetrics({
    required this.currentStreak,
    required this.bestStreak,
  });

  /// Consecutive correct answers at the end of the session.
  final int currentStreak;

  /// Longest consecutive run of correct answers achieved during the session.
  final int bestStreak;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is QuizStreakMetrics &&
        other.currentStreak == currentStreak &&
        other.bestStreak == bestStreak;
  }

  @override
  int get hashCode => Object.hash(currentStreak, bestStreak);
}

/// Detailed XP reward calculation for a completed quiz session.
@immutable
class XpRewardBreakdown {
  /// Creates an [XpRewardBreakdown].
  const XpRewardBreakdown({
    required this.baseXp,
    required this.difficultyBonusXp,
    required this.streakBonusXp,
    required this.accuracyBonusXp,
    required this.modeBonusXp,
  });

  /// Zero XP reward when no answers were scored correctly.
  static const XpRewardBreakdown zero = XpRewardBreakdown(
    baseXp: 0,
    difficultyBonusXp: 0,
    streakBonusXp: 0,
    accuracyBonusXp: 0,
    modeBonusXp: 0,
  );

  /// Base XP awarded for correct answers.
  final int baseXp;

  /// Extra XP earned from medium and hard questions.
  final int difficultyBonusXp;

  /// Extra XP earned from consecutive answer streaks.
  final int streakBonusXp;

  /// Extra XP earned for high session accuracy.
  final int accuracyBonusXp;

  /// Extra XP earned from timed or mistake-review completion.
  final int modeBonusXp;

  /// Total XP earned across all reward components.
  int get totalXp =>
      baseXp +
      difficultyBonusXp +
      streakBonusXp +
      accuracyBonusXp +
      modeBonusXp;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is XpRewardBreakdown &&
        other.baseXp == baseXp &&
        other.difficultyBonusXp == difficultyBonusXp &&
        other.streakBonusXp == streakBonusXp &&
        other.accuracyBonusXp == accuracyBonusXp &&
        other.modeBonusXp == modeBonusXp;
  }

  @override
  int get hashCode => Object.hash(
        baseXp,
        difficultyBonusXp,
        streakBonusXp,
        accuracyBonusXp,
        modeBonusXp,
      );
}

/// Computed score, accuracy, streaks, and XP summary for a quiz attempt.
@immutable
class QuizScoreSummary {
  /// Creates a [QuizScoreSummary].
  const QuizScoreSummary({
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.pointsScore,
    required this.accuracy,
    required this.streaks,
    required this.xpReward,
    required this.mistakenQuestionIds,
  });

  /// Total questions evaluated.
  final int totalQuestions;

  /// Number of correct answers.
  final int correctCount;

  /// Number of incorrect or unanswered questions.
  final int incorrectCount;

  /// Number of skipped or timed-out questions (`selectedOptionIndex == null`).
  final int unansweredCount;

  /// Weighted quiz score points.
  final int pointsScore;

  /// Accuracy fraction in `[0.0, 1.0]`.
  final double accuracy;

  /// In-quiz consecutive-answer streaks.
  final QuizStreakMetrics streaks;

  /// Breakdown of XP earned.
  final XpRewardBreakdown xpReward;

  /// Question IDs missed during the session.
  final List<String> mistakenQuestionIds;

  /// Rounded percentage score in `[0, 100]`.
  int get percentage => (accuracy * 100).round();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is QuizScoreSummary &&
        other.totalQuestions == totalQuestions &&
        other.correctCount == correctCount &&
        other.incorrectCount == incorrectCount &&
        other.unansweredCount == unansweredCount &&
        other.pointsScore == pointsScore &&
        other.accuracy == accuracy &&
        other.streaks == streaks &&
        other.xpReward == xpReward &&
        listEquals(other.mistakenQuestionIds, mistakenQuestionIds);
  }

  @override
  int get hashCode => Object.hash(
        totalQuestions,
        correctCount,
        incorrectCount,
        unansweredCount,
        pointsScore,
        accuracy,
        streaks,
        xpReward,
        Object.hashAll(mistakenQuestionIds),
      );
}

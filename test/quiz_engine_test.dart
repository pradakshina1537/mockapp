import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/services/quiz_engine.dart';

void main() {
  const QuizEngine engine = QuizEngine();

  group('QuizEngine question pool filtering', () {
    test('filters by category region, difficulty, and type', () {
      final List<QuizQuestion> pool = engine.buildQuestionPool(
        categoryRegion: 'South Asia',
        difficulty: QuizDifficulty.medium,
        type: QuizQuestionType.trueFalse,
      );

      expect(pool, isNotEmpty);
      for (final QuizQuestion q in pool) {
        expect(topicById(q.topicId)?.region, 'South Asia');
        expect(q.difficulty, QuizDifficulty.medium);
        expect(q.type, QuizQuestionType.trueFalse);
      }
    });

    test('filters by mistake bank IDs and respects limit/shuffle', () {
      final List<QuizQuestion> mistakesPool = engine.buildQuestionPool(
        mistakeBankIds: const <String>['q-01', 'q-05', 'q-20'],
      );
      expect(
        mistakesPool.map((QuizQuestion q) => q.id).toSet(),
        <String>{'q-01', 'q-05', 'q-20'},
      );

      expect(
        engine.buildQuestionPool(mistakeBankIds: const <String>[]),
        isEmpty,
      );

      final List<QuizQuestion> limited = engine.buildQuestionPool(
        difficulty: QuizDifficulty.easy,
        shuffle: true,
        limit: 5,
        random: math.Random(42),
      );
      expect(limited.length, 5);
      expect(limited.every((QuizQuestion q) => q.difficulty == QuizDifficulty.easy), isTrue);
    });
  });

  group('QuizEngine scoring, streaks, and XP rewards', () {
    const List<QuizQuestion> sampleQuestions = <QuizQuestion>[
      QuizQuestion.trueFalse(
        id: 's-1',
        topicId: 'topic-01',
        prompt: 'Easy question',
        difficulty: QuizDifficulty.easy,
        isTrue: true,
        explanation: 'Explanation 1',
      ),
      QuizQuestion.trueFalse(
        id: 's-2',
        topicId: 'topic-01',
        prompt: 'Medium question',
        difficulty: QuizDifficulty.medium,
        isTrue: true,
        explanation: 'Explanation 2',
      ),
      QuizQuestion.trueFalse(
        id: 's-3',
        topicId: 'topic-02',
        prompt: 'Hard question',
        difficulty: QuizDifficulty.hard,
        isTrue: true,
        explanation: 'Explanation 3',
      ),
      QuizQuestion.trueFalse(
        id: 's-4',
        topicId: 'topic-02',
        prompt: 'Missed question',
        difficulty: QuizDifficulty.medium,
        isTrue: false,
        explanation: 'Explanation 4',
      ),
    ];

    test('computes weighted points, answer streaks, and XP breakdown', () {
      const List<QuizAnswer> answers = <QuizAnswer>[
        QuizAnswer(questionId: 's-1', selectedOptionIndex: 0, isCorrect: true),
        QuizAnswer(questionId: 's-2', selectedOptionIndex: 0, isCorrect: true),
        QuizAnswer(questionId: 's-3', selectedOptionIndex: 0, isCorrect: true),
        QuizAnswer(questionId: 's-4', selectedOptionIndex: null, isCorrect: false),
      ];

      final QuizScoreSummary summary = engine.evaluateSession(
        answers: answers,
        questions: sampleQuestions,
        mode: QuizMode.timed,
      );

      // 10 (easy) + 15 (medium) + 20 (hard) = 45 points.
      expect(summary.totalQuestions, 4);
      expect(summary.correctCount, 3);
      expect(summary.incorrectCount, 1);
      expect(summary.unansweredCount, 1);
      expect(summary.pointsScore, 45);
      expect(summary.accuracy, 0.75);
      expect(summary.percentage, 75);
      expect(summary.streaks.bestStreak, 3);
      expect(summary.streaks.currentStreak, 0);
      expect(summary.mistakenQuestionIds, <String>['s-4']);

      // XP: base 30 + difficulty (0+5+10=15) + streak (3*2=6) + accuracy (0) + timed (10) = 61
      expect(summary.xpReward.baseXp, 30);
      expect(summary.xpReward.difficultyBonusXp, 15);
      expect(summary.xpReward.streakBonusXp, 6);
      expect(summary.xpReward.accuracyBonusXp, 0);
      expect(summary.xpReward.modeBonusXp, 10);
      expect(summary.xpReward.totalXp, 61);
    });

    test('awards 100% accuracy bonus and zero XP when all answers fail', () {
      const List<QuizAnswer> perfect = <QuizAnswer>[
        QuizAnswer(questionId: 's-1', selectedOptionIndex: 0, isCorrect: true),
      ];
      final QuizScoreSummary perfectSummary = engine.evaluateSession(
        answers: perfect,
        questions: sampleQuestions,
        mode: QuizMode.mistakeReview,
      );
      expect(perfectSummary.xpReward.accuracyBonusXp, 25);
      expect(perfectSummary.xpReward.modeBonusXp, 10);
      expect(perfectSummary.xpReward.totalXp, 45);

      const List<QuizAnswer> zeroAnswers = <QuizAnswer>[
        QuizAnswer(questionId: 's-1', selectedOptionIndex: 1, isCorrect: false),
      ];
      final QuizScoreSummary zeroSummary = engine.evaluateSession(
        answers: zeroAnswers,
        questions: sampleQuestions,
        mode: QuizMode.practice,
      );
      expect(zeroSummary.xpReward, XpRewardBreakdown.zero);
      expect(zeroSummary.xpReward.totalXp, 0);
    });

    test('advances daily streak and builds QuizAttempt', () {
      final LearningStreak day1 = engine.nextDailyStreak(
        LearningStreak.empty,
        activityDate: DateTime.utc(2026, 12, 29),
      );
      final LearningStreak day2 = engine.nextDailyStreak(
        day1,
        activityDate: DateTime.utc(2026, 12, 30),
      );
      expect(day2.currentStreak, 2);
      expect(day2.longestStreak, 2);

      final DateTime start = DateTime.utc(2026, 12, 30, 11, 0);
      final QuizAttempt attempt = engine.buildAttempt(
        id: 'att-1',
        mode: QuizMode.timed,
        questions: sampleQuestions,
        answers: const <QuizAnswer>[],
        startedAt: start,
        timeLimitSeconds: 180,
        elapsedSeconds: 95,
      );
      expect(attempt.topicIds, <String>['topic-01', 'topic-02']);
      expect(attempt.completedAt, start.add(const Duration(seconds: 95)));
      expect(attempt.timeLimitSeconds, 180);
    });
  });

  group('QuizEngine duration formatting', () {
    test('formats MM:SS, HH:MM:SS, compact labels, and clamps negatives', () {
      expect(engine.formatDuration(-5), '00:00');
      expect(engine.formatDuration(0), '00:00');
      expect(engine.formatDuration(65), '01:05');
      expect(engine.formatDuration(3661), '01:01:01');
      expect(engine.formatDurationValue(const Duration(minutes: 5)), '05:00');

      expect(engine.formatDurationCompact(-1), '0s');
      expect(engine.formatDurationCompact(45), '45s');
      expect(engine.formatDurationCompact(245), '4m 5s');
      expect(engine.formatDurationCompact(300), '5m');
      expect(engine.formatDurationCompact(3720), '1h 2m');
    });
  });
}

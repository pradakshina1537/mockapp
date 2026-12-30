import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/services/quiz_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Prompt 25 dataset integrity', () {
    test('provides full heritage catalog exceeding baseline thresholds with valid links', () {
      expect(heritageDomains.length, greaterThanOrEqualTo(6));
      expect(heritageTopics.length, greaterThanOrEqualTo(36));
      expect(learningFacts.length, greaterThanOrEqualTo(72));
      expect(quizQuestions.length, greaterThanOrEqualTo(84));

      final Set<String> topicIds =
          heritageTopics.map((HeritageTopic t) => t.id).toSet();
      expect(topicIds.length, heritageTopics.length);

      for (final LearningFact fact in learningFacts) {
        expect(fact.factText.trim(), isNotEmpty);
        expect(fact.example.trim(), isNotEmpty);
        expect(fact.historicalContext.trim(), isNotEmpty);
      }

      for (final QuizQuestion q in quizQuestions) {
        expect(topicIds.contains(q.topicId), isTrue);
        expect(q.explanation.trim(), isNotEmpty);
        expect(q.correctOptionIndex, inInclusiveRange(0, q.options.length - 1));
      }
    });
  });

  group('Prompt 25 QuizEngine rules', () {
    const QuizEngine engine = QuizEngine();

    test('filters pools, scores answers, tracks streaks, formats durations, and computes XP', () {
      final List<QuizQuestion> filtered = engine.buildQuestionPool(
        categoryRegion: 'Mediterranean',
        difficulty: QuizDifficulty.medium,
        limit: 2,
      );
      expect(filtered.length, 2);

      final List<QuizAnswer> answers = filtered
          .map(
            (QuizQuestion q) => QuizAnswer(
              questionId: q.id,
              selectedOptionIndex: q.correctOptionIndex,
              isCorrect: true,
            ),
          )
          .toList();

      final QuizScoreSummary summary = engine.evaluateSession(
        answers: answers,
        questions: filtered,
        mode: QuizMode.timed,
      );
      expect(summary.pointsScore, 30);
      expect(summary.accuracy, 1.0);
      expect(summary.streaks.bestStreak, 2);
      expect(summary.xpReward.totalXp, 65); // 20 base + 10 diff + 25 acc + 10 timed
      expect(engine.formatDuration(95), '01:35');
    });
  });

  group('Prompt 25 ProgressStorageService persistence', () {
    test('persists profiles, progress, theme, and per-question timer durations', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProgressStorageService storage =
          await ProgressStorageService.create();

      final LearnerProfile profile = LearnerProfile(
        id: 'u-p25',
        displayName: 'Explorer',
        avatar: HeritageAvatar.laurelCrest,
        pin: '1357',
        createdAt: DateTime.utc(2026, 12, 30),
      );
      await storage.upsertProfile(profile);
      await storage.saveActiveUserId(profile.id);
      await storage.toggleBookmark('topic-01');
      await storage.markTopicStudied('topic-01');
      await storage.addXp(120);
      await storage.saveThemeMode(ThemeMode.dark);
      await storage.savePerQuestionSeconds(45);

      expect(storage.getActiveProfile(), equals(profile));
      expect(storage.loadBookmarks(), <String>['topic-01']);
      expect(storage.loadStudiedTopics(), <String>['topic-01']);
      expect(storage.loadXp(), 120);
      expect(storage.loadThemeMode(), ThemeMode.dark);
      expect(storage.loadPerQuestionSeconds(), 45);

      await storage.clearUserProgress(profile.id);
      expect(storage.loadBookmarks(), isEmpty);
      expect(storage.loadXp(), 0);
    });
  });
}

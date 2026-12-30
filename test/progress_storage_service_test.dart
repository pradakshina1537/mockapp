import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProgressStorageService', () {
    late ProgressStorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      storage = await ProgressStorageService.create();
    });

    test('persists profiles, active user id, and deletes cleanly', () async {
      final LearnerProfile p1 = LearnerProfile(
        id: 'u-1',
        displayName: 'Aarav',
        avatar: HeritageAvatar.laurelCrest,
        pin: '1234',
        createdAt: DateTime.utc(2026, 12, 30),
      );
      final LearnerProfile guest = LearnerProfile.guest(
        id: 'u-guest',
        createdAt: DateTime.utc(2026, 12, 30),
      );

      await storage.upsertProfile(p1);
      await storage.upsertProfile(guest);
      await storage.saveActiveUserId('u-1');

      expect(storage.loadProfiles(), <LearnerProfile>[p1, guest]);
      expect(storage.loadActiveUserId(), 'u-1');
      expect(storage.getActiveProfile(), equals(p1));

      final LearnerProfile updated = p1.copyWith(totalPoints: 200);
      await storage.upsertProfile(updated);
      expect(storage.getProfileById('u-1')?.totalPoints, 200);

      await storage.deleteProfile('u-1');
      expect(storage.loadActiveUserId(), isNull);
      expect(storage.loadProfiles(), <LearnerProfile>[guest]);
    });

    test('persists bookmarks and studied topics scoped by active user', () async {
      await storage.saveActiveUserId('u-1');
      expect(await storage.toggleBookmark('topic-01'), isTrue);
      expect(storage.isBookmarked('topic-01'), isTrue);
      expect(await storage.toggleBookmark('topic-01'), isFalse);
      expect(storage.loadBookmarks(), isEmpty);

      await storage.saveBookmarks(<String>['topic-02', 'topic-03']);
      await storage.markTopicStudied('topic-01');
      await storage.markTopicStudied('topic-02');

      expect(storage.loadBookmarks(), <String>['topic-02', 'topic-03']);
      expect(storage.loadStudiedTopics(), <String>['topic-01', 'topic-02']);

      // Switching to another user isolates progress.
      await storage.saveActiveUserId('u-2');
      expect(storage.loadBookmarks(), isEmpty);
      expect(storage.loadStudiedTopics(), isEmpty);
    });

    test('persists quiz attempts and syncs mistakes automatically', () async {
      await storage.saveActiveUserId('u-1');

      final QuizAttempt first = QuizAttempt(
        id: 'a-1',
        mode: QuizMode.practice,
        topicIds: const <String>['topic-01'],
        answers: const <QuizAnswer>[
          QuizAnswer(questionId: 'q-01', selectedOptionIndex: 0, isCorrect: true),
          QuizAnswer(questionId: 'q-02', selectedOptionIndex: 1, isCorrect: false),
        ],
        startedAt: DateTime.utc(2026, 12, 30, 9, 0),
        completedAt: DateTime.utc(2026, 12, 30, 9, 2),
      );
      await storage.recordQuizAttempt(first);

      expect(storage.loadQuizAttempts(), <QuizAttempt>[first]);
      expect(storage.loadMistakes(), <String>['q-02']);

      // Answering q-02 correctly in mistakeReview resolves it from mistakes.
      final QuizAttempt review = QuizAttempt(
        id: 'a-2',
        mode: QuizMode.mistakeReview,
        topicIds: const <String>['topic-01'],
        answers: const <QuizAnswer>[
          QuizAnswer(questionId: 'q-02', selectedOptionIndex: 0, isCorrect: true),
        ],
        startedAt: DateTime.utc(2026, 12, 30, 9, 5),
        completedAt: DateTime.utc(2026, 12, 30, 9, 6),
      );
      await storage.recordQuizAttempt(review);

      expect(storage.loadQuizAttempts().length, 2);
      expect(storage.loadMistakes(), isEmpty);
    });

    test('persists XP and daily streaks across consecutive and missed days', () async {
      await storage.saveActiveUserId('u-1');

      expect(storage.loadXp(), 0);
      expect(await storage.addXp(50), 50);
      expect(await storage.addXp(75), 125);

      final LearningStreak day1 = await storage.recordDailyActivity(
        date: DateTime.utc(2026, 12, 10, 14, 0),
      );
      expect(day1.currentStreak, 1);
      expect(day1.longestStreak, 1);

      // Same day is idempotent.
      final LearningStreak sameDay = await storage.recordDailyActivity(
        date: DateTime.utc(2026, 12, 10, 21, 0),
      );
      expect(sameDay.currentStreak, 1);

      // Next day increments streak.
      final LearningStreak day2 = await storage.recordDailyActivity(
        date: DateTime.utc(2026, 12, 11, 8, 0),
      );
      expect(day2.currentStreak, 2);
      expect(day2.longestStreak, 2);

      // Skipping a day resets current streak to 1 while preserving longestStreak.
      final LearningStreak afterGap = await storage.recordDailyActivity(
        date: DateTime.utc(2026, 12, 14, 9, 0),
      );
      expect(afterGap.currentStreak, 1);
      expect(afterGap.longestStreak, 2);
    });

    test('persists theme mode and timer durations and survives corrupt JSON', () async {
      await storage.saveThemeMode(ThemeMode.dark);
      await storage.saveTimerDurationSeconds(240);
      await storage.saveTimerDurations(<QuizDifficulty, int>{
        QuizDifficulty.easy: 120,
        QuizDifficulty.medium: 240,
        QuizDifficulty.hard: 360,
      });

      expect(storage.loadThemeMode(), ThemeMode.dark);
      expect(storage.loadTimerDurationSeconds(), 240);
      expect(storage.timerDurationForDifficulty(QuizDifficulty.easy), 120);
      expect(storage.timerDurationForDifficulty(QuizDifficulty.hard), 360);

      // Corrupt JSON falls back gracefully without throwing.
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learner_profiles': '{not-valid-json',
        'timer_durations_by_difficulty': 'broken',
      });
      final ProgressStorageService resilient =
          await ProgressStorageService.create();
      expect(resilient.loadProfiles(), isEmpty);
      expect(
        resilient.timerDurationForDifficulty(QuizDifficulty.medium),
        ProgressStorageService.defaultDifficultyTimerDurations[QuizDifficulty.medium],
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_badges_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppState hydration, auth, filtering, spotlights, and badges', () {
    late DateTime currentTime;

    Future<AppState> createHydratedState({
      Map<String, Object> initialPrefs = const <String, Object>{},
    }) async {
      SharedPreferences.setMockInitialValues(initialPrefs);
      final ProgressStorageService storage =
          await ProgressStorageService.create();
      final AppState state = AppState(
        storage: storage,
        clock: () => currentTime,
      );
      await state.hydrate();
      return state;
    }

    setUp(() {
      currentTime = DateTime.utc(2026, 12, 30, 11, 0);
    });

    test('hydrates stored profile, theme, timer duration, and study progress', () async {
      final LearnerProfile seeded = LearnerProfile(
        id: 'u-seed',
        displayName: 'Kavya',
        avatar: HeritageAvatar.scrollKeeper,
        pin: '4321',
        totalPoints: 300,
        createdAt: DateTime.utc(2026, 12, 1),
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProgressStorageService preStorage =
          await ProgressStorageService.create();
      await preStorage.upsertProfile(seeded);
      await preStorage.saveActiveUserId(seeded.id);
      await preStorage.saveThemeMode(ThemeMode.dark);
      await preStorage.saveTimerDurationSeconds(420);
      await preStorage.saveXp(300, userId: seeded.id);
      await preStorage.markTopicStudied('topic-01', userId: seeded.id);

      final AppState state = AppState(
        storage: preStorage,
        clock: () => currentTime,
      );
      await state.hydrate();

      expect(state.isHydrated, isTrue);
      expect(state.isSignedIn, isTrue);
      expect(state.activeProfile?.displayName, 'Kavya');
      expect(state.themeMode, ThemeMode.dark);
      expect(state.timerDurationSeconds, 420);
      expect(state.xp, 300);
      expect(state.rankTitle, 'Archive Curator');
      expect(state.studiedTopics, <String>{'topic-01'});
      expect(
        state.unlockedBadges.map((b) => b.id),
        containsAll(<String>['badge-first-study', 'badge-xp-250']),
      );
    });

    test('manages registration, PIN login, guest mode, and logout', () async {
      final AppState state = await createHydratedState();
      expect(state.isSignedIn, isFalse);

      // Rejects empty name and invalid PIN.
      final AuthActionResult emptyName = await state.registerProfile(
        displayName: '   ',
        avatar: HeritageAvatar.terracottaVessel,
      );
      expect(emptyName.success, isFalse);

      final AuthActionResult badPin = await state.registerProfile(
        displayName: 'Rohan',
        avatar: HeritageAvatar.terracottaVessel,
        pin: '12a',
      );
      expect(badPin.success, isFalse);

      // Valid registration with 4-digit PIN.
      final AuthActionResult created = await state.registerProfile(
        displayName: 'Rohan',
        avatar: HeritageAvatar.terracottaVessel,
        pin: '2468',
      );
      expect(created.success, isTrue);
      expect(state.isSignedIn, isTrue);
      final String rohanId = created.profile!.id;

      await state.logout();
      expect(state.isSignedIn, isFalse);

      // Wrong PIN rejected; valid PIN succeeds.
      final AuthActionResult wrongPin = await state.loginWithProfile(
        profileId: rohanId,
        pin: '0000',
      );
      expect(wrongPin.success, isFalse);

      final AuthActionResult validLogin = await state.loginWithProfile(
        profileId: rohanId,
        pin: '2468',
      );
      expect(validLogin.success, isTrue);
      expect(state.activeUserId, rohanId);

      // Guest mode works without PIN.
      final AuthActionResult guest = await state.continueAsGuest();
      expect(guest.success, isTrue);
      expect(state.activeProfile?.isGuest, isTrue);
    });

    test('filters topics by region, tag, bookmark, and search query', () async {
      final AppState state = await createHydratedState();
      await state.continueAsGuest();
      expect(state.filteredTopics.length, 40);

      state.setRegionFilter('South Asia');
      expect(state.filteredTopics.length, 4);

      state.setSearchQuery('lapis');
      expect(state.filteredTopics.length, 1);
      expect(state.filteredTopics.first.id, 'topic-04');

      state.clearTopicFilters();
      expect(state.filteredTopics.length, 40);

      await state.toggleBookmark('topic-14');
      state.setBookmarkedOnly(true);
      expect(state.filteredTopics.map((HeritageTopic t) => t.id), <String>['topic-14']);

      state.setBookmarkedOnly(false);
      state.setTagFilter('astronomy');
      expect(state.filteredTopics.length, greaterThanOrEqualTo(2));
    });

    test('selects deterministic daily spotlights per calendar date', () async {
      final AppState state = await createHydratedState();
      final List<HeritageTopic> dayA1 = state.selectDailySpotlights(
        date: DateTime.utc(2026, 12, 30),
        count: 3,
      );
      final List<HeritageTopic> dayA2 = state.selectDailySpotlights(
        date: DateTime.utc(2026, 12, 30),
        count: 3,
      );
      final List<HeritageTopic> dayB = state.selectDailySpotlights(
        date: DateTime.utc(2026, 12, 31),
        count: 3,
      );

      expect(dayA1.length, 3);
      expect(dayA1, equals(dayA2));
      expect(dayA1.map((HeritageTopic t) => t.region).toSet().length, 3);
      expect(dayB.length, 3);
      expect(dayB.map((HeritageTopic t) => t.id).toList(),
          isNot(equals(dayA1.map((HeritageTopic t) => t.id).toList())));
    });

    test('calculates rank titles, badges, and scoreboard on quiz completion', () async {
      final AppState state = await createHydratedState();
      await state.registerProfile(
        displayName: 'Ananya',
        avatar: HeritageAvatar.gildedLantern,
      );

      expect(state.rankTitle, 'Novice Chronicler');
      expect(state.nextRankTitle, 'Field Apprentice');
      expect(state.xpToNextRank, 100);
      expect(rankTierForXp(1500).title, 'Master Antiquarian');
      expect(rankTierForXp(2500).title, 'Grand Historian');

      final List<QuizQuestion> questions = state.quizEngine.buildQuestionPool(
        difficulty: QuizDifficulty.hard,
        limit: 3,
      );
      final List<QuizAnswer> perfectAnswers = questions
          .map(
            (QuizQuestion q) => QuizAnswer(
              questionId: q.id,
              selectedOptionIndex: q.correctOptionIndex,
              isCorrect: true,
            ),
          )
          .toList();

      await state.recordCompletedQuiz(
        mode: QuizMode.timed,
        questions: questions,
        answers: perfectAnswers,
        startedAt: currentTime.subtract(const Duration(minutes: 2)),
        difficulty: QuizDifficulty.hard,
        timeLimitSeconds: 180,
        elapsedSeconds: 120,
      );

      // 3 hard correct: base 30 + diff 30 + streak 6 + accuracy 25 + timed 10 = 101 XP.
      expect(state.xp, 101);
      expect(state.rankTitle, 'Field Apprentice');
      expect(state.streak.currentStreak, 1);
      expect(
        state.unlockedBadges.map((b) => b.id),
        containsAll(<String>['badge-first-quiz', 'badge-perfect-quiz']),
      );
      expect(state.scoreboard.entries.first.displayName, 'Ananya');
      expect(state.scoreboard.entries.first.score, 101);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/models/scoreboard_entry.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppState Prompt 10 mastery, delta, and benchmark leaderboard', () {
    late DateTime now;

    Future<AppState> createState() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProgressStorageService storage =
          await ProgressStorageService.create();
      final AppState state = AppState(storage: storage, clock: () => now);
      await state.hydrate();
      await state.registerProfile(
        displayName: 'Meera',
        avatar: HeritageAvatar.antiqueCompass,
      );
      return state;
    }

    setUp(() {
      now = DateTime.utc(2026, 12, 30, 12, 0);
    });

    test('computes category mastery across all 10 heritage domains', () async {
      final AppState state = await createState();
      await state.markTopicStudied('topic-01');
      await state.markTopicStudied('topic-02');

      final List<QuizQuestion> southAsiaQuestions =
          state.quizEngine.buildQuestionPool(
        categoryRegion: 'South Asia',
        limit: 2,
      );
      await state.recordCompletedQuiz(
        mode: QuizMode.practice,
        questions: southAsiaQuestions,
        answers: southAsiaQuestions
            .map(
              (QuizQuestion q) => QuizAnswer(
                questionId: q.id,
                selectedOptionIndex: q.correctOptionIndex,
                isCorrect: true,
              ),
            )
            .toList(),
        startedAt: now.subtract(const Duration(minutes: 1)),
      );

      final List<CategoryMastery> masteries = state.categoryMasteries;
      expect(masteries.length, 10);

      final CategoryMastery southAsia = masteries.firstWhere(
        (CategoryMastery m) => m.domain.region == 'South Asia',
      );
      // 2/4 studied (0.5 * 0.4 = 0.2) + 2/2 correct (1.0 * 0.6 = 0.6) = 80%.
      expect(southAsia.studiedTopics, 2);
      expect(southAsia.totalTopics, 4);
      expect(southAsia.quizAnswered, 2);
      expect(southAsia.quizCorrect, 2);
      expect(southAsia.masteryPercentage, 80);

      final CategoryMastery europe = masteries.firstWhere(
        (CategoryMastery m) => m.domain.region == 'Europe',
      );
      expect(europe.masteryPercentage, 0);
    });

    test('calculates improvement delta across consecutive quiz attempts', () async {
      final AppState state = await createState();
      expect(state.improvementDelta, isNull);

      final List<QuizQuestion> pool = state.quizEngine.buildQuestionPool(limit: 4);
      // Attempt 1: 1/4 = 25%
      await state.recordCompletedQuiz(
        mode: QuizMode.practice,
        questions: pool,
        answers: <QuizAnswer>[
          QuizAnswer(questionId: pool[0].id, selectedOptionIndex: pool[0].correctOptionIndex, isCorrect: true),
          QuizAnswer(questionId: pool[1].id, selectedOptionIndex: 99, isCorrect: false),
          QuizAnswer(questionId: pool[2].id, selectedOptionIndex: 99, isCorrect: false),
          QuizAnswer(questionId: pool[3].id, selectedOptionIndex: 99, isCorrect: false),
        ],
        startedAt: now,
      );
      expect(state.improvementDelta, isNull);

      // Attempt 2: 3/4 = 75% -> delta = +50%
      now = now.add(const Duration(minutes: 5));
      await state.recordCompletedQuiz(
        mode: QuizMode.practice,
        questions: pool,
        answers: <QuizAnswer>[
          QuizAnswer(questionId: pool[0].id, selectedOptionIndex: pool[0].correctOptionIndex, isCorrect: true),
          QuizAnswer(questionId: pool[1].id, selectedOptionIndex: pool[1].correctOptionIndex, isCorrect: true),
          QuizAnswer(questionId: pool[2].id, selectedOptionIndex: pool[2].correctOptionIndex, isCorrect: true),
          QuizAnswer(questionId: pool[3].id, selectedOptionIndex: 99, isCorrect: false),
        ],
        startedAt: now,
      );
      expect(state.improvementDelta, closeTo(0.5, 1e-9));
      expect(state.improvementDeltaPercent, 50);
    });

    test('sorts offline benchmark scholar leaderboard and awards flashcard +15 XP', () async {
      final AppState state = await createState();
      await state.completeFlashcardDeck();
      expect(state.xp, 15);
      expect(state.streak.currentStreak, 1);

      final List<QuizQuestion> pool = state.quizEngine.buildQuestionPool(
        difficulty: QuizDifficulty.hard,
        limit: 4,
      );
      await state.recordCompletedQuiz(
        mode: QuizMode.timed,
        questions: pool,
        answers: pool
            .map(
              (QuizQuestion q) => QuizAnswer(
                questionId: q.id,
                selectedOptionIndex: q.correctOptionIndex,
                isCorrect: true,
              ),
            )
            .toList(),
        startedAt: now,
      );

      final List<ScoreboardEntry> byScore =
          state.benchmarkLeaderboard(sortMode: ScoreboardSortMode.score);
      expect(byScore.length, 7);
      expect(byScore.first.displayName, 'Aria Sen');
      expect(state.isBenchmarkScholar(byScore.first), isTrue);
      expect(state.activeUserBenchmarkRank(sortMode: ScoreboardSortMode.score), 6);

      final List<ScoreboardEntry> byAccuracy =
          state.benchmarkLeaderboard(sortMode: ScoreboardSortMode.accuracy);
      expect(byAccuracy.first.displayName, 'Meera');

      final List<ScoreboardEntry> byRecent =
          state.benchmarkLeaderboard(sortMode: ScoreboardSortMode.recent);
      expect(byRecent.first.displayName, 'Meera');
    });
  });
}

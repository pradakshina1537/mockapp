import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/progress_screen.dart';
import 'package:mockapp/screens/quiz_results_screen.dart';
import 'package:mockapp/screens/quiz_runner_screen.dart';
import 'package:mockapp/screens/quiz_setup_screen.dart';
import 'package:mockapp/screens/scoreboard_screen.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/app_theme.dart';
import 'package:mockapp/widgets/category_mastery_card.dart';
import 'package:mockapp/widgets/feedback_banner.dart';
import 'package:mockapp/widgets/score_trend_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppState> createReadyState() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProgressStorageService storage = await ProgressStorageService.create();
    final AppState state = AppState(storage: storage);
    await state.hydrate();
    await state.continueAsGuest();
    return state;
  }

  testWidgets('FeedbackBanner renders correct, incorrect, and timedOut in light and dark themes', (WidgetTester tester) async {
    for (final ThemeData theme in <ThemeData>[
      AppTheme.lightTheme,
      AppTheme.darkTheme,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                FeedbackBanner(
                  status: QuizFeedbackStatus.correct,
                  explanation: 'Correct explanation',
                ),
                FeedbackBanner(
                  status: QuizFeedbackStatus.incorrect,
                  explanation: 'Incorrect explanation',
                  correctAnswer: '1:2:4',
                ),
                FeedbackBanner(
                  status: QuizFeedbackStatus.timedOut,
                  explanation: 'Timed out explanation',
                  correctAnswer: 'Beeswax',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text('Timed Out'), findsOneWidget);
      expect(find.text('Correct explanation'), findsOneWidget);
      expect(find.text('Correct answer: 1:2:4'), findsOneWidget);
      expect(find.text('Correct answer: Beeswax'), findsOneWidget);
    }
  });

  testWidgets('QuizSetupScreen resizes question count and launches QuizRunnerScreen -> QuizResultsScreen', (WidgetTester tester) async {
    final AppState appState = await createReadyState();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: QuizSetupScreen(appState: appState)),
      ),
    );

    expect(find.text('Configure Quiz'), findsOneWidget);

    // Filter to South Asia Easy and resize count cleanly.
    await tester.tap(find.text('South Asia'));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Easy'));
    await tester.pump();

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Decrease question count'));
    await tester.pump();
    await tester.tap(find.textContaining('Start Quiz'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizRunnerScreen), findsOneWidget);
    expect(find.text('Streak 0'), findsOneWidget);

    // Toggle Fact Clue.
    await tester.tap(find.text('Fact Clue'));
    await tester.pump();
    expect(find.byIcon(Icons.info_outline), findsOneWidget);

    // Answer questions until QuizResultsScreen appears.
    while (find.byType(QuizResultsScreen).evaluate().isEmpty) {
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(FeedbackBanner), findsOneWidget);
      final Finder nextOrResults = find.text('View Results').evaluate().isNotEmpty
          ? find.text('View Results')
          : find.text('Next Question');
      await tester.tap(nextOrResults);
      await tester.pumpAndSettle();
    }

    expect(find.byType(QuizResultsScreen), findsOneWidget);
    expect(find.text('Final Score'), findsOneWidget);
    expect(find.textContaining('Answer Review'), findsOneWidget);
  });

  testWidgets('QuizRunnerScreen handles countdown timer expiration with Timed Out feedback', (WidgetTester tester) async {
    final AppState appState = await createReadyState();
    final List<QuizQuestion> questions =
        appState.quizEngine.buildQuestionPool(limit: 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QuizRunnerScreen(
          appState: appState,
          questions: questions,
          mode: QuizMode.timed,
          perQuestionSeconds: 2,
        ),
      ),
    );

    expect(find.text('00:02'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(find.text('Timed Out'), findsOneWidget);
    expect(find.byType(FeedbackBanner), findsOneWidget);
  });

  testWidgets('QuizResultsScreen expands answer review and retries missed questions', (WidgetTester tester) async {
    final AppState appState = await createReadyState();
    final List<QuizQuestion> pool =
        appState.quizEngine.buildQuestionPool(limit: 2);
    final List<QuizAnswer> answers = <QuizAnswer>[
      QuizAnswer(
        questionId: pool[0].id,
        selectedOptionIndex: pool[0].correctOptionIndex,
        isCorrect: true,
      ),
      QuizAnswer(
        questionId: pool[1].id,
        selectedOptionIndex: (pool[1].correctOptionIndex + 1) % pool[1].options.length,
        isCorrect: false,
      ),
    ];
    final summary = appState.quizEngine.evaluateSession(
      answers: answers,
      questions: pool,
      mode: QuizMode.practice,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QuizResultsScreen(
          appState: appState,
          questions: pool,
          answers: answers,
          summary: summary,
          mode: QuizMode.practice,
          elapsedSeconds: 45,
          previousBestAccuracy: 0.4,
        ),
      ),
    );

    expect(find.text('1 / 2 (50%)'), findsOneWidget);
    expect(find.textContaining('New personal best!'), findsOneWidget);
    expect(find.text('Retry Missed (1)'), findsOneWidget);

    await tester.tap(find.byType(ExpansionTile).first);
    await tester.pumpAndSettle();
    expect(find.text(pool[0].explanation), findsOneWidget);

    await tester.tap(find.text('Retry Missed (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizRunnerScreen), findsOneWidget);
    expect(find.text('Question 1 of 1'), findsOneWidget);
  });

  testWidgets('ScoreboardScreen, ScoreTrendChart, and CategoryMasteryCard render and sort', (WidgetTester tester) async {
    final AppState appState = await createReadyState();
    await appState.markTopicStudied('topic-01');
    final List<QuizQuestion> pool =
        appState.quizEngine.buildQuestionPool(limit: 2);
    await appState.recordCompletedQuiz(
      mode: QuizMode.practice,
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
      startedAt: DateTime.now().toUtc(),
      elapsedSeconds: 30,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ScoreboardScreen(appState: appState)),
      ),
    );

    expect(find.text('Scholar Leaderboard'), findsOneWidget);
    expect(find.text('Accuracy'), findsOneWidget);
    expect(find.text('Quizzes'), findsOneWidget);

    await tester.tap(find.text('Accuracy'));
    await tester.pump();
    await tester.tap(find.text('Quizzes'));
    await tester.pump();

    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(find.text('Top Runs History'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ProgressScreen(appState: appState),
        ),
      ),
    );
    expect(find.byType(ScoreTrendChart), findsOneWidget);
    expect(find.byType(CategoryMasteryCard), findsWidgets);

    // Direct standalone CategoryMasteryCard verification.
    final CategoryMastery sampleMastery = CategoryMastery(
      domain: heritageDomains.first,
      totalTopics: 4,
      studiedTopics: 2,
      quizAnswered: 2,
      quizCorrect: 2,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CategoryMasteryCard(mastery: sampleMastery)),
      ),
    );
    expect(find.text('80%'), findsOneWidget);
  });
}

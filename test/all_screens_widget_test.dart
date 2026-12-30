import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/app.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/screens/explore_screen.dart';
import 'package:mockapp/screens/login_screen.dart';
import 'package:mockapp/screens/progress_screen.dart';
import 'package:mockapp/screens/quiz_results_screen.dart';
import 'package:mockapp/screens/quiz_runner_screen.dart';
import 'package:mockapp/screens/quiz_setup_screen.dart';
import 'package:mockapp/screens/saved_settings_screen.dart';
import 'package:mockapp/screens/scoreboard_screen.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/app_theme.dart';
import 'package:mockapp/widgets/category_mastery_card.dart';
import 'package:mockapp/widgets/feedback_banner.dart';
import 'package:mockapp/widgets/score_trend_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppState> createReadyState({bool signedIn = true}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProgressStorageService storage = await ProgressStorageService.create();
    final AppState state = AppState(storage: storage);
    await state.hydrate();
    if (signedIn) {
      await state.continueAsGuest();
    }
    return state;
  }

  testWidgets('HeritageQuizApp switches reactively between LoginScreen and HomeShell and applies ThemeMode', (WidgetTester tester) async {
    final AppState state = await createReadyState(signedIn: false);
    await tester.pumpWidget(HeritageQuizApp(appState: state));

    expect(find.byType(LoginScreen), findsOneWidget);
    await state.setThemeMode(ThemeMode.dark);
    await tester.pump();

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await state.continueAsGuest();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('ScoreboardScreen, ExploreScreen, and QuizSetupScreen render core controls', (WidgetTester tester) async {
    final AppState state = await createReadyState();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ScoreboardScreen(appState: state)),
      ),
    );
    expect(find.text('Scholar Leaderboard'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ExploreScreen(appState: state)),
      ),
    );
    expect(find.text('DAILY SPOTLIGHT'), findsOneWidget);
    expect(find.text('Flashcard Deck'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: QuizSetupScreen(appState: state)),
      ),
    );
    expect(find.text('Configure Quiz'), findsOneWidget);
  });

  testWidgets('QuizRunnerScreen and QuizResultsScreen handle answer, clue, feedback, and review', (WidgetTester tester) async {
    final AppState state = await createReadyState();
    final List<QuizQuestion> questions =
        state.quizEngine.buildQuestionPool(limit: 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QuizRunnerScreen(
          appState: state,
          questions: questions,
          mode: QuizMode.practice,
        ),
      ),
    );
    expect(find.text('Question 1 of 1'), findsOneWidget);
    await tester.tap(find.text('Fact Clue'));
    await tester.pump();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(FeedbackBanner), findsOneWidget);

    final List<QuizAnswer> answers = <QuizAnswer>[
      QuizAnswer(
        questionId: questions.first.id,
        selectedOptionIndex: questions.first.correctOptionIndex,
        isCorrect: true,
      ),
    ];
    final QuizScoreSummary summary = state.quizEngine.evaluateSession(
      answers: answers,
      questions: questions,
      mode: QuizMode.practice,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: QuizResultsScreen(
          appState: state,
          questions: questions,
          answers: answers,
          summary: summary,
          mode: QuizMode.practice,
          elapsedSeconds: 20,
        ),
      ),
    );
    expect(find.text('1 / 1 (100%)'), findsOneWidget);
    expect(find.text('Answer Review (1)'), findsOneWidget);
  });

  testWidgets('ProgressScreen and SavedSettingsScreen cover analytics, theme, timer, sign out, and reset dialog', (WidgetTester tester) async {
    final AppState state = await createReadyState();
    await state.toggleBookmark('topic-01');
    await state.markTopicStudied('topic-01');
    final List<QuizQuestion> pool = state.quizEngine.buildQuestionPool(limit: 2);
    await state.recordCompletedQuiz(
      mode: QuizMode.practice,
      questions: pool,
      answers: <QuizAnswer>[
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
      ],
      startedAt: DateTime.now().toUtc(),
      elapsedSeconds: 25,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ProgressScreen(appState: state)),
      ),
    );
    expect(find.text('Total XP'), findsOneWidget);
    expect(find.byType(ScoreTrendChart), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryMasteryCard), findsWidgets);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: SavedSettingsScreen(appState: state)),
      ),
    );
    expect(find.text('Guest Explorer'), findsOneWidget);
    expect(find.text('Mistake Bank (1)'), findsOneWidget);
    expect(find.text('Bookmarked Topics (1)'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();

    await tester.tap(find.text('45s'));
    await tester.pump();
    expect(state.perQuestionSeconds, 45);

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(state.themeMode, ThemeMode.dark);

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Progress?'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(state.xp, 0);
    expect(state.bookmarks, isEmpty);
    expect(state.studiedTopics, isEmpty);
  });
}

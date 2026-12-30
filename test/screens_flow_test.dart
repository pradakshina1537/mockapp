import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/app.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/screens/flashcards_screen.dart';
import 'package:mockapp/screens/topic_detail_screen.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/widgets/fact_example_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppState> createReadyAppState() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProgressStorageService storage = await ProgressStorageService.create();
    final AppState state = AppState(storage: storage);
    await state.hydrate();
    return state;
  }

  testWidgets('LoginScreen guest flow enters HomeShell with 5 NavigationBar tabs and IndexedStack', (WidgetTester tester) async {
    final AppState appState = await createReadyAppState();
    await tester.pumpWidget(MockApp(appState: appState));

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(appState.isSignedIn, isTrue);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(IndexedStack), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Scores'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    // Search in Explore tab, switch tabs, and verify IndexedStack preserves input.
    await tester.enterText(
      find.widgetWithText(TextField, 'Search topics, facts, or eras...'),
      'lapis',
    );
    await tester.pump();
    expect(find.text('Curated Topics (1)'), findsOneWidget);

    await tester.tap(find.text('Scores'));
    await tester.pump();
    expect(find.text('Scholar Leaderboard'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pump();
    expect(find.text('Curated Topics (1)'), findsOneWidget);
  });

  testWidgets('ExploreScreen shows saved pill, spotlight card, and opens TopicDetailScreen', (WidgetTester tester) async {
    final AppState appState = await createReadyAppState();
    await appState.continueAsGuest();

    await tester.pumpWidget(MockApp(appState: appState));
    expect(find.text('0 Saved'), findsOneWidget);
    expect(find.text('DAILY SPOTLIGHT'), findsOneWidget);
    expect(find.text('Flashcard Deck'), findsOneWidget);

    // Open a topic detail screen via the primary spotlight button.
    await tester.tap(find.text('Read Spotlight'));
    await tester.pumpAndSettle();

    // Toggle bookmark and mark as studied while header actions are visible.
    await tester.tap(find.byTooltip('Bookmark Topic'));
    await tester.pump();
    expect(appState.bookmarks.length, 1);

    await tester.tap(find.text('Mark as Studied'));
    await tester.pumpAndSettle();
    expect(appState.studiedTopics.length, 1);

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.byType(FactExampleTile), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Fact 2'), findsOneWidget);
  });

  testWidgets('FlashcardsScreen flips cards, supports Review Again & Got It, and awards +15 XP', (WidgetTester tester) async {
    final AppState appState = await createReadyAppState();
    await appState.continueAsGuest();
    final HeritageTopic singleTopic = heritageTopics.first; // 2 facts

    await tester.pumpWidget(
      MaterialApp(
        home: FlashcardsScreen(
          appState: appState,
          topics: <HeritageTopic>[singleTopic],
          deckTitle: singleTopic.title,
        ),
      ),
    );

    expect(find.text('Mastered 0 of 2'), findsOneWidget);
    expect(find.text('KEY HERITAGE FACT'), findsOneWidget);

    // Tap card to flip to example & historical context.
    await tester.tap(find.text('KEY HERITAGE FACT'));
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLE'), findsOneWidget);
    expect(find.text('HISTORICAL CONTEXT'), findsOneWidget);

    // Re-queue first card via Review Again.
    await tester.tap(find.text('Review Again'));
    await tester.pumpAndSettle();
    expect(find.text('Remaining: 2 • Re-queued: 1'), findsOneWidget);

    // Master both cards via Got It.
    await tester.tap(find.text('Got It'));
    await tester.pumpAndSettle();
    expect(find.text('Mastered 1 of 2'), findsOneWidget);

    await tester.tap(find.text('Got It'));
    await tester.pumpAndSettle();

    expect(find.text('Deck Complete!'), findsOneWidget);
    expect(find.text('+15 Bonus XP Earned'), findsOneWidget);
    expect(appState.xp, 15);
  });
}

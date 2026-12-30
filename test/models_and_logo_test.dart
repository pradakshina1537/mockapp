import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';
import 'package:mockapp/theme/app_theme.dart';
import 'package:mockapp/widgets/heritage_logo.dart';

void main() {
  group('HeritageLogo', () {
    testWidgets('renders compact header variant and vertical login variant', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(kToolbarHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: HeritageLogo.header(title: 'HeaderBrand'),
              ),
            ),
            body: Center(
              child: HeritageLogo.login(
                title: 'LoginBrand',
                subtitle: 'Living Heritage',
              ),
            ),
          ),
        ),
      );

      expect(find.text('HeaderBrand'), findsOneWidget);
      expect(find.text('LoginBrand'), findsOneWidget);
      expect(find.text('Living Heritage'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('renders emblem-only mode when showWordmark is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: HeritageLogo(
              title: 'HiddenWordmark',
              showWordmark: false,
            ),
          ),
        ),
      );

      expect(find.text('HiddenWordmark'), findsNothing);
      expect(find.bySemanticsLabel('HiddenWordmark heritage emblem'), findsOneWidget);
    });
  });

  group('HeritageTopic & LearningFact models', () {
    const LearningFact fact = LearningFact(
      id: 'fact-01',
      topicId: 'topic-01',
      factText: 'Terracotta bricks were fired in stepped kilns for structural durability.',
      example: 'Great Bath masonry at Mohenjo-daro using bitumen waterproofing.',
      historicalContext: 'Mature Harappan urban planning around 2600-1900 BCE.',
    );

    const HeritageTopic topic = HeritageTopic(
      id: 'topic-01',
      title: 'Indus Valley Baked Brick Architecture',
      region: 'South Asia',
      era: 'Bronze Age (2600-1900 BCE)',
      summary: 'Standardized kiln-fired masonry and urban drainage systems.',
      tags: <String>['architecture', 'terracotta', 'urbanism'],
      facts: <LearningFact>[fact],
    );

    test('supports equality, copyWith, and JSON round-trip', () {
      final Map<String, dynamic> topicJson = topic.toJson();
      final HeritageTopic restored = HeritageTopic.fromJson(topicJson);
      expect(restored, equals(topic));
      expect(restored.hashCode, equals(topic.hashCode));

      final HeritageTopic updated = topic.copyWith(region: 'Indus Basin');
      expect(updated.region, 'Indus Basin');
      expect(updated.title, topic.title);

      final LearningFact updatedFact = fact.copyWith(
        example: 'Citadel granary foundations at Harappa.',
      );
      expect(updatedFact.id, fact.id);
      expect(updatedFact.factText, fact.factText);
      expect(updatedFact.historicalContext, fact.historicalContext);
      expect(updatedFact.example, 'Citadel granary foundations at Harappa.');
    });

    test('LearningFact.fromJson handles lowercase aliases', () {
      final LearningFact fromAliases = LearningFact.fromJson(<String, dynamic>{
        'id': 'fact-02',
        'facttext': 'Natural mineral pigments resisted fading.',
        'example': 'Ajanta mural lapis lazuli accents.',
        'historicalcontext': 'Gupta-Vakataka patronage in the 5th century CE.',
      });

      expect(fromAliases.id, 'fact-02');
      expect(fromAliases.factText, 'Natural mineral pigments resisted fading.');
      expect(fromAliases.example, 'Ajanta mural lapis lazuli accents.');
      expect(
        fromAliases.historicalContext,
        'Gupta-Vakataka patronage in the 5th century CE.',
      );
    });
  });
}

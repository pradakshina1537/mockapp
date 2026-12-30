import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';

void main() {
  group('heritage_topics_data integrity', () {
    test('contains exactly 10 heritage domains, 40 curated topics, and 80 learning facts', () {
      expect(heritageDomains.length, 10);
      expect(heritageTopics.length, 40);
      expect(learningFacts.length, 80);

      final Set<String> domainRegions =
          heritageDomains.map((HeritageDomain d) => d.region).toSet();
      expect(domainRegions.length, 10);

      for (final HeritageDomain domain in heritageDomains) {
        final List<HeritageTopic> regionTopics = topicsForRegion(domain.region);
        expect(
          regionTopics.length,
          4,
          reason: 'Expected 4 topics for ${domain.region}',
        );
      }
    });

    test('all topics and learning facts have unique IDs and non-empty fields', () {
      final Set<String> topicIds = <String>{};
      final Set<String> factIds = <String>{};

      for (final HeritageTopic topic in heritageTopics) {
        expect(topicIds.add(topic.id), isTrue, reason: 'Duplicate ${topic.id}');
        expect(topic.title.trim(), isNotEmpty);
        expect(topic.region.trim(), isNotEmpty);
        expect(topic.era.trim(), isNotEmpty);
        expect(topic.summary.trim(), isNotEmpty);
        expect(topic.tags, isNotEmpty);
        expect(topic.facts.length, 2);

        for (final LearningFact fact in topic.facts) {
          expect(factIds.add(fact.id), isTrue, reason: 'Duplicate ${fact.id}');
          expect(fact.topicId, topic.id);
          expect(fact.factText.trim(), isNotEmpty);
          expect(fact.example.trim(), isNotEmpty);
          expect(fact.historicalContext.trim(), isNotEmpty);
        }
      }

      expect(topicIds.length, 40);
      expect(factIds.length, 80);
    });

    test('lookup helpers resolve topics and facts accurately', () {
      final HeritageTopic? harappan = topicById('topic-01');
      expect(harappan, isNotNull);
      expect(harappan!.title, contains('Harappan'));
      expect(factsForTopic('topic-01').length, 2);
      expect(topicById('missing-topic'), isNull);
    });
  });
}

import 'package:mockapp/data/heritage_categories_data.dart';
import 'package:mockapp/data/topics_part_one.dart';
import 'package:mockapp/data/topics_part_two.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learning_fact.dart';

export 'package:mockapp/data/heritage_categories_data.dart'
    show HeritageDomain, heritageDomains;

/// Complete catalog of 40 curated [HeritageTopic] records across 10 heritage
/// domains, each containing structured [LearningFact] entries.
final List<HeritageTopic> heritageTopics = List<HeritageTopic>.unmodifiable(
  <HeritageTopic>[
    ...heritageTopicsPartOne,
    ...heritageTopicsPartTwo,
  ],
);

/// Flattened catalog of all 80 structured [LearningFact] entries across the
/// 40 curated topics.
final List<LearningFact> learningFacts = List<LearningFact>.unmodifiable(
  heritageTopics.expand((HeritageTopic topic) => topic.facts),
);

/// Returns all [HeritageTopic] entries belonging to [region].
List<HeritageTopic> topicsForRegion(String region) {
  final String normalized = region.trim().toLowerCase();
  return heritageTopics
      .where((HeritageTopic topic) => topic.region.toLowerCase() == normalized)
      .toList(growable: false);
}

/// Finds a [HeritageTopic] by its unique [id], or returns `null`.
HeritageTopic? topicById(String id) {
  for (final HeritageTopic topic in heritageTopics) {
    if (topic.id == id) {
      return topic;
    }
  }
  return null;
}

/// Returns all [LearningFact] entries linked to [topicId].
List<LearningFact> factsForTopic(String topicId) {
  final HeritageTopic? topic = topicById(topicId);
  if (topic != null) {
    return topic.facts;
  }
  return learningFacts
      .where((LearningFact fact) => fact.topicId == topicId)
      .toList(growable: false);
}

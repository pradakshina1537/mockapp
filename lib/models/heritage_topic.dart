import 'package:flutter/foundation.dart';
import 'package:mockapp/models/learning_fact.dart';

/// Represents a cultural or historical heritage subject with metadata and
/// associated [LearningFact] entries.
@immutable
class HeritageTopic {
  /// Creates a [HeritageTopic].
  const HeritageTopic({
    required this.id,
    required this.title,
    required this.region,
    required this.era,
    required this.summary,
    required this.tags,
    this.facts = const <LearningFact>[],
  });

  /// Deserializes a [HeritageTopic] from a JSON map.
  factory HeritageTopic.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTags = json['tags'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawFacts = json['facts'] as List<dynamic>? ?? const <dynamic>[];
    return HeritageTopic(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      region: json['region'] as String? ?? '',
      era: json['era'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      tags: List<String>.unmodifiable(rawTags.map((dynamic e) => e.toString())),
      facts: List<LearningFact>.unmodifiable(
        rawFacts
            .whereType<Map<String, dynamic>>()
            .map(LearningFact.fromJson),
      ),
    );
  }

  /// Unique identifier for the topic.
  final String id;

  /// Display title of the heritage topic.
  final String title;

  /// Geographic or cultural region associated with the topic.
  final String region;

  /// Historical period or era (e.g., `"Bronze Age"`, `"14th Century CE"`).
  final String era;

  /// Concise overview summarizing the topic's significance.
  final String summary;

  /// Searchable thematic tags.
  final List<String> tags;

  /// Learning facts linked to this topic.
  final List<LearningFact> facts;

  /// Returns a copy of this [HeritageTopic] with specified fields replaced.
  HeritageTopic copyWith({
    String? id,
    String? title,
    String? region,
    String? era,
    String? summary,
    List<String>? tags,
    List<LearningFact>? facts,
  }) {
    return HeritageTopic(
      id: id ?? this.id,
      title: title ?? this.title,
      region: region ?? this.region,
      era: era ?? this.era,
      summary: summary ?? this.summary,
      tags: tags ?? this.tags,
      facts: facts ?? this.facts,
    );
  }

  /// Serializes this [HeritageTopic] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'region': region,
      'era': era,
      'summary': summary,
      'tags': tags,
      'facts': facts.map((LearningFact fact) => fact.toJson()).toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is HeritageTopic &&
        other.id == id &&
        other.title == title &&
        other.region == region &&
        other.era == era &&
        other.summary == summary &&
        listEquals(other.tags, tags) &&
        listEquals(other.facts, facts);
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        region,
        era,
        summary,
        Object.hashAll(tags),
        Object.hashAll(facts),
      );

  @override
  String toString() {
    return 'HeritageTopic(id: $id, title: $title, region: $region, era: $era)';
  }
}

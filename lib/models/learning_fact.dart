import 'package:flutter/foundation.dart';

/// A curated fact tied to a [HeritageTopic], capturing the core statement,
/// a concrete example, and its broader historical context.
@immutable
class LearningFact {
  /// Creates a [LearningFact].
  const LearningFact({
    required this.id,
    required this.factText,
    required this.example,
    required this.historicalContext,
    this.topicId,
  });

  /// Deserializes a [LearningFact] from a JSON map.
  factory LearningFact.fromJson(Map<String, dynamic> json) {
    return LearningFact(
      id: json['id'] as String? ?? '',
      topicId: json['topicId'] as String? ?? json['topic_id'] as String?,
      factText: (json['factText'] ?? json['facttext'] ?? json['fact_text'] ?? '') as String,
      example: json['example'] as String? ?? '',
      historicalContext: (json['historicalContext'] ??
          json['historicalcontext'] ??
          json['historical_context'] ??
          '') as String,
    );
  }

  /// Unique identifier for this learning fact.
  final String id;

  /// Optional identifier of the parent [HeritageTopic].
  final String? topicId;

  /// Primary educational fact statement.
  final String factText;

  /// Concrete illustration or real-world example of the fact.
  final String example;

  /// Broader historical background situating the fact in time and culture.
  final String historicalContext;

  /// Returns a copy of this [LearningFact] with specified fields replaced.
  LearningFact copyWith({
    String? id,
    String? topicId,
    String? factText,
    String? example,
    String? historicalContext,
  }) {
    return LearningFact(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      factText: factText ?? this.factText,
      example: example ?? this.example,
      historicalContext: historicalContext ?? this.historicalContext,
    );
  }

  /// Serializes this [LearningFact] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      if (topicId != null) 'topicId': topicId,
      'factText': factText,
      'example': example,
      'historicalContext': historicalContext,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is LearningFact &&
        other.id == id &&
        other.topicId == topicId &&
        other.factText == factText &&
        other.example == example &&
        other.historicalContext == historicalContext;
  }

  @override
  int get hashCode => Object.hash(id, topicId, factText, example, historicalContext);

  @override
  String toString() {
    return 'LearningFact(id: $id, topicId: $topicId, factText: $factText)';
  }
}

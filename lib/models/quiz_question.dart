import 'package:flutter/foundation.dart';

/// Difficulty tiers supported by heritage quizzes.
enum QuizDifficulty {
  easy,
  medium,
  hard;

  /// Parses a [QuizDifficulty] from a serialized string, defaulting to
  /// [QuizDifficulty.medium] if unrecognized.
  static QuizDifficulty fromName(String? value) {
    final String normalized = (value ?? '').trim().toLowerCase();
    return QuizDifficulty.values.firstWhere(
      (QuizDifficulty d) => d.name.toLowerCase() == normalized,
      orElse: () => QuizDifficulty.medium,
    );
  }
}

/// Question formats supported by heritage quizzes.
enum QuizQuestionType {
  multipleChoice,
  trueFalse;

  /// Parses a [QuizQuestionType] from camelCase or snake_case names.
  static QuizQuestionType fromName(String? value) {
    final String normalized = (value ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '');
    switch (normalized) {
      case 'truefalse':
        return QuizQuestionType.trueFalse;
      case 'multiplechoice':
      default:
        return QuizQuestionType.multipleChoice;
    }
  }
}

/// A single quiz question linked to a heritage topic and optional learning fact.
@immutable
class QuizQuestion {
  /// Creates a [QuizQuestion].
  const QuizQuestion({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.type,
    required this.difficulty,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
    this.factId,
  });

  /// Convenience constructor for true/false questions.
  const QuizQuestion.trueFalse({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.difficulty,
    required bool isTrue,
    required this.explanation,
    this.factId,
  })  : type = QuizQuestionType.trueFalse,
        options = const <String>['True', 'False'],
        correctOptionIndex = isTrue ? 0 : 1;

  /// Deserializes a [QuizQuestion] from a JSON map.
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawOptions =
        json['options'] as List<dynamic>? ?? const <dynamic>[];
    final QuizQuestionType parsedType =
        QuizQuestionType.fromName(json['type'] as String?);
    final List<String> parsedOptions = rawOptions.isEmpty &&
            parsedType == QuizQuestionType.trueFalse
        ? const <String>['True', 'False']
        : List<String>.unmodifiable(rawOptions.map((dynamic e) => e.toString()));

    return QuizQuestion(
      id: json['id'] as String? ?? '',
      topicId: (json['topicId'] ?? json['topic_id'] ?? '') as String,
      factId: (json['factId'] ?? json['fact_id']) as String?,
      prompt: json['prompt'] as String? ?? '',
      type: parsedType,
      difficulty: QuizDifficulty.fromName(json['difficulty'] as String?),
      options: parsedOptions,
      correctOptionIndex: (json['correctOptionIndex'] ??
          json['correct_option_index'] ??
          0) as int,
      explanation: json['explanation'] as String? ?? '',
    );
  }

  /// Unique identifier for this question.
  final String id;

  /// Identifier of the associated heritage topic.
  final String topicId;

  /// Optional identifier of the [LearningFact] backing this question.
  final String? factId;

  /// Question text presented to the learner.
  final String prompt;

  /// Question format ([QuizQuestionType.multipleChoice] or [QuizQuestionType.trueFalse]).
  final QuizQuestionType type;

  /// Difficulty tier ([QuizDifficulty.easy], [QuizDifficulty.medium], or [QuizDifficulty.hard]).
  final QuizDifficulty difficulty;

  /// Ordered answer choices.
  final List<String> options;

  /// Zero-based index of the correct option in [options].
  final int correctOptionIndex;

  /// Explanation shown after answering.
  final String explanation;

  /// The text of the correct option, or an empty string if [correctOptionIndex]
  /// is out of range.
  String get correctAnswer =>
      correctOptionIndex >= 0 && correctOptionIndex < options.length
          ? options[correctOptionIndex]
          : '';

  /// Returns whether [selectedIndex] matches [correctOptionIndex].
  bool isCorrectSelection(int? selectedIndex) =>
      selectedIndex != null && selectedIndex == correctOptionIndex;

  /// Returns a copy of this [QuizQuestion] with specified fields replaced.
  QuizQuestion copyWith({
    String? id,
    String? topicId,
    String? factId,
    String? prompt,
    QuizQuestionType? type,
    QuizDifficulty? difficulty,
    List<String>? options,
    int? correctOptionIndex,
    String? explanation,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      factId: factId ?? this.factId,
      prompt: prompt ?? this.prompt,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation ?? this.explanation,
    );
  }

  /// Serializes this [QuizQuestion] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'topicId': topicId,
      if (factId != null) 'factId': factId,
      'prompt': prompt,
      'type': type.name,
      'difficulty': difficulty.name,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
      'explanation': explanation,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is QuizQuestion &&
        other.id == id &&
        other.topicId == topicId &&
        other.factId == factId &&
        other.prompt == prompt &&
        other.type == type &&
        other.difficulty == difficulty &&
        listEquals(other.options, options) &&
        other.correctOptionIndex == correctOptionIndex &&
        other.explanation == explanation;
  }

  @override
  int get hashCode => Object.hash(
        id,
        topicId,
        factId,
        prompt,
        type,
        difficulty,
        Object.hashAll(options),
        correctOptionIndex,
        explanation,
      );

  @override
  String toString() {
    return 'QuizQuestion(id: $id, type: ${type.name}, difficulty: ${difficulty.name})';
  }
}

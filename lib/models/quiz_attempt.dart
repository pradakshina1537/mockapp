import 'package:flutter/foundation.dart';
import 'package:mockapp/models/quiz_question.dart';

/// Session modes supported by heritage quizzes.
enum QuizMode {
  practice,
  timed,
  mistakeReview;

  /// Parses a [QuizMode] from camelCase, snake_case, or space-separated names.
  static QuizMode fromName(String? value) {
    final String normalized = (value ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');
    switch (normalized) {
      case 'timed':
        return QuizMode.timed;
      case 'mistakereview':
        return QuizMode.mistakeReview;
      case 'practice':
      default:
        return QuizMode.practice;
    }
  }
}

/// Recorded response for a single [QuizQuestion] within a [QuizAttempt].
@immutable
class QuizAnswer {
  /// Creates a [QuizAnswer].
  const QuizAnswer({
    required this.questionId,
    required this.isCorrect,
    this.selectedOptionIndex,
    this.timeSpentSeconds = 0,
  });

  /// Deserializes a [QuizAnswer] from a JSON map.
  factory QuizAnswer.fromJson(Map<String, dynamic> json) {
    return QuizAnswer(
      questionId: (json['questionId'] ?? json['question_id'] ?? '') as String,
      selectedOptionIndex:
          (json['selectedOptionIndex'] ?? json['selected_option_index']) as int?,
      isCorrect: (json['isCorrect'] ?? json['is_correct'] ?? false) as bool,
      timeSpentSeconds:
          (json['timeSpentSeconds'] ?? json['time_spent_seconds'] ?? 0) as int,
    );
  }

  /// Identifier of the answered [QuizQuestion].
  final String questionId;

  /// Option index chosen by the learner, or `null` if skipped/unanswered.
  final int? selectedOptionIndex;

  /// Whether the recorded answer was correct.
  final bool isCorrect;

  /// Seconds spent on this question.
  final int timeSpentSeconds;

  /// Returns a copy of this [QuizAnswer] with specified fields replaced.
  QuizAnswer copyWith({
    String? questionId,
    int? selectedOptionIndex,
    bool? isCorrect,
    int? timeSpentSeconds,
  }) {
    return QuizAnswer(
      questionId: questionId ?? this.questionId,
      selectedOptionIndex: selectedOptionIndex ?? this.selectedOptionIndex,
      isCorrect: isCorrect ?? this.isCorrect,
      timeSpentSeconds: timeSpentSeconds ?? this.timeSpentSeconds,
    );
  }

  /// Serializes this [QuizAnswer] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'questionId': questionId,
      'selectedOptionIndex': selectedOptionIndex,
      'isCorrect': isCorrect,
      'timeSpentSeconds': timeSpentSeconds,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is QuizAnswer &&
        other.questionId == questionId &&
        other.selectedOptionIndex == selectedOptionIndex &&
        other.isCorrect == isCorrect &&
        other.timeSpentSeconds == timeSpentSeconds;
  }

  @override
  int get hashCode =>
      Object.hash(questionId, selectedOptionIndex, isCorrect, timeSpentSeconds);
}

/// Represents a learner's quiz session, tracking mode, difficulty, timing,
/// and per-question outcomes.
@immutable
class QuizAttempt {
  /// Creates a [QuizAttempt].
  const QuizAttempt({
    required this.id,
    required this.mode,
    required this.topicIds,
    required this.answers,
    required this.startedAt,
    this.difficulty,
    this.completedAt,
    this.timeLimitSeconds,
    this.elapsedSeconds = 0,
  });

  /// Deserializes a [QuizAttempt] from a JSON map.
  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTopics =
        (json['topicIds'] ?? json['topic_ids'] ?? const <dynamic>[])
            as List<dynamic>;
    final List<dynamic> rawAnswers =
        json['answers'] as List<dynamic>? ?? const <dynamic>[];
    final String? difficultyRaw = json['difficulty'] as String?;
    final String? completedRaw =
        (json['completedAt'] ?? json['completed_at']) as String?;

    return QuizAttempt(
      id: json['id'] as String? ?? '',
      mode: QuizMode.fromName(json['mode'] as String?),
      difficulty:
          difficultyRaw == null ? null : QuizDifficulty.fromName(difficultyRaw),
      topicIds: List<String>.unmodifiable(
        rawTopics.map((dynamic e) => e.toString()),
      ),
      answers: List<QuizAnswer>.unmodifiable(
        rawAnswers.whereType<Map<String, dynamic>>().map(QuizAnswer.fromJson),
      ),
      startedAt: DateTime.parse(
        (json['startedAt'] ?? json['started_at']) as String,
      ),
      completedAt:
          completedRaw == null ? null : DateTime.parse(completedRaw),
      timeLimitSeconds:
          (json['timeLimitSeconds'] ?? json['time_limit_seconds']) as int?,
      elapsedSeconds:
          (json['elapsedSeconds'] ?? json['elapsed_seconds'] ?? 0) as int,
    );
  }

  /// Unique identifier for this attempt.
  final String id;

  /// Mode under which the quiz was taken (`practice`, `timed`, or `mistakeReview`).
  final QuizMode mode;

  /// Optional difficulty filter applied to the session (`null` for mixed).
  final QuizDifficulty? difficulty;

  /// Topic identifiers included in this attempt.
  final List<String> topicIds;

  /// Recorded per-question answers.
  final List<QuizAnswer> answers;

  /// Timestamp when the attempt began.
  final DateTime startedAt;

  /// Timestamp when the attempt finished, or `null` if in progress.
  final DateTime? completedAt;

  /// Optional total time limit in seconds (typically used in [QuizMode.timed]).
  final int? timeLimitSeconds;

  /// Total elapsed time in seconds.
  final int elapsedSeconds;

  /// Total number of recorded answers.
  int get totalQuestions => answers.length;

  /// Number of correctly answered questions.
  int get correctCount =>
      answers.where((QuizAnswer answer) => answer.isCorrect).length;

  /// Number of incorrect or skipped answers.
  int get incorrectCount => totalQuestions - correctCount;

  /// Fraction of correct answers in `[0.0, 1.0]`.
  double get accuracy =>
      totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;

  /// Identifiers of questions answered incorrectly, ready for [QuizMode.mistakeReview].
  List<String> get mistakenQuestionIds => answers
      .where((QuizAnswer answer) => !answer.isCorrect)
      .map((QuizAnswer answer) => answer.questionId)
      .toList(growable: false);

  /// Whether the attempt has been completed.
  bool get isCompleted => completedAt != null;

  /// Returns a copy of this [QuizAttempt] with specified fields replaced.
  QuizAttempt copyWith({
    String? id,
    QuizMode? mode,
    QuizDifficulty? difficulty,
    List<String>? topicIds,
    List<QuizAnswer>? answers,
    DateTime? startedAt,
    DateTime? completedAt,
    int? timeLimitSeconds,
    int? elapsedSeconds,
  }) {
    return QuizAttempt(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      difficulty: difficulty ?? this.difficulty,
      topicIds: topicIds ?? this.topicIds,
      answers: answers ?? this.answers,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      timeLimitSeconds: timeLimitSeconds ?? this.timeLimitSeconds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }

  /// Serializes this [QuizAttempt] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'mode': mode.name,
      if (difficulty != null) 'difficulty': difficulty!.name,
      'topicIds': topicIds,
      'answers': answers.map((QuizAnswer answer) => answer.toJson()).toList(),
      'startedAt': startedAt.toIso8601String(),
      if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      if (timeLimitSeconds != null) 'timeLimitSeconds': timeLimitSeconds,
      'elapsedSeconds': elapsedSeconds,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is QuizAttempt &&
        other.id == id &&
        other.mode == mode &&
        other.difficulty == difficulty &&
        listEquals(other.topicIds, topicIds) &&
        listEquals(other.answers, answers) &&
        other.startedAt == startedAt &&
        other.completedAt == completedAt &&
        other.timeLimitSeconds == timeLimitSeconds &&
        other.elapsedSeconds == elapsedSeconds;
  }

  @override
  int get hashCode => Object.hash(
        id,
        mode,
        difficulty,
        Object.hashAll(topicIds),
        Object.hashAll(answers),
        startedAt,
        completedAt,
        timeLimitSeconds,
        elapsedSeconds,
      );

  @override
  String toString() {
    return 'QuizAttempt(id: $id, mode: ${mode.name}, score: $correctCount/$totalQuestions)';
  }
}

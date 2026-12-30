import 'package:flutter/foundation.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';

/// A single learner score record displayed on a [Scoreboard].
@immutable
class ScoreboardEntry {
  /// Creates a [ScoreboardEntry].
  const ScoreboardEntry({
    required this.id,
    required this.learnerId,
    required this.displayName,
    required this.avatar,
    required this.score,
    required this.achievedAt,
    this.isGuest = false,
    this.correctAnswers = 0,
    this.totalQuestions = 0,
    this.mode = QuizMode.practice,
    this.difficulty,
  });

  /// Deserializes a [ScoreboardEntry] from a JSON map.
  factory ScoreboardEntry.fromJson(Map<String, dynamic> json) {
    final String? difficultyRaw = json['difficulty'] as String?;
    return ScoreboardEntry(
      id: json['id'] as String? ?? '',
      learnerId: (json['learnerId'] ?? json['learner_id'] ?? '') as String,
      displayName:
          (json['displayName'] ?? json['display_name'] ?? 'Learner') as String,
      avatar: HeritageAvatar.fromName(json['avatar'] as String?),
      isGuest: (json['isGuest'] ?? json['is_guest'] ?? false) as bool,
      score: json['score'] as int? ?? 0,
      correctAnswers:
          (json['correctAnswers'] ?? json['correct_answers'] ?? 0) as int,
      totalQuestions:
          (json['totalQuestions'] ?? json['total_questions'] ?? 0) as int,
      mode: QuizMode.fromName(json['mode'] as String?),
      difficulty:
          difficultyRaw == null ? null : QuizDifficulty.fromName(difficultyRaw),
      achievedAt: DateTime.parse(
        (json['achievedAt'] ?? json['achieved_at']) as String,
      ),
    );
  }

  /// Unique entry identifier.
  final String id;

  /// Identifier of the [LearnerProfile] that produced this score.
  final String learnerId;

  /// Learner display name snapshot at the time of the score.
  final String displayName;

  /// Learner avatar snapshot.
  final HeritageAvatar avatar;

  /// Whether the score was recorded in guest mode.
  final bool isGuest;

  /// Points earned for the session.
  final int score;

  /// Number of correct answers in the session.
  final int correctAnswers;

  /// Total questions attempted in the session.
  final int totalQuestions;

  /// Quiz mode in which the score was achieved.
  final QuizMode mode;

  /// Optional difficulty filter for the session.
  final QuizDifficulty? difficulty;

  /// Timestamp when the entry was recorded.
  final DateTime achievedAt;

  /// Accuracy ratio in `[0.0, 1.0]`.
  double get accuracy =>
      totalQuestions == 0 ? 0.0 : correctAnswers / totalQuestions;

  /// Returns a copy of this [ScoreboardEntry] with specified fields replaced.
  ScoreboardEntry copyWith({
    String? id,
    String? learnerId,
    String? displayName,
    HeritageAvatar? avatar,
    bool? isGuest,
    int? score,
    int? correctAnswers,
    int? totalQuestions,
    QuizMode? mode,
    QuizDifficulty? difficulty,
    DateTime? achievedAt,
  }) {
    return ScoreboardEntry(
      id: id ?? this.id,
      learnerId: learnerId ?? this.learnerId,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      isGuest: isGuest ?? this.isGuest,
      score: score ?? this.score,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      mode: mode ?? this.mode,
      difficulty: difficulty ?? this.difficulty,
      achievedAt: achievedAt ?? this.achievedAt,
    );
  }

  /// Serializes this [ScoreboardEntry] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'learnerId': learnerId,
      'displayName': displayName,
      'avatar': avatar.name,
      'isGuest': isGuest,
      'score': score,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
      'mode': mode.name,
      if (difficulty != null) 'difficulty': difficulty!.name,
      'achievedAt': achievedAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ScoreboardEntry &&
        other.id == id &&
        other.learnerId == learnerId &&
        other.displayName == displayName &&
        other.avatar == avatar &&
        other.isGuest == isGuest &&
        other.score == score &&
        other.correctAnswers == correctAnswers &&
        other.totalQuestions == totalQuestions &&
        other.mode == mode &&
        other.difficulty == difficulty &&
        other.achievedAt == achievedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        learnerId,
        displayName,
        avatar,
        isGuest,
        score,
        correctAnswers,
        totalQuestions,
        mode,
        difficulty,
        achievedAt,
      );

  @override
  String toString() {
    return 'ScoreboardEntry(id: $id, displayName: $displayName, score: $score)';
  }
}

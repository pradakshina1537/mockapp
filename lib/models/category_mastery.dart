import 'package:flutter/foundation.dart';
import 'package:mockapp/data/heritage_categories_data.dart';

/// Mastery metrics for a single [HeritageDomain] combining topic study
/// progress and quiz accuracy.
@immutable
class CategoryMastery {
  /// Creates a [CategoryMastery].
  const CategoryMastery({
    required this.domain,
    required this.totalTopics,
    required this.studiedTopics,
    required this.quizAnswered,
    required this.quizCorrect,
  });

  /// Heritage domain represented by these metrics.
  final HeritageDomain domain;

  /// Total curated topics in [domain].
  final int totalTopics;

  /// Number of topics studied by the active learner in [domain].
  final int studiedTopics;

  /// Number of quiz answers recorded for topics in [domain].
  final int quizAnswered;

  /// Number of correct quiz answers recorded for topics in [domain].
  final int quizCorrect;

  /// Fraction of [totalTopics] studied in `[0.0, 1.0]`.
  double get studyRatio =>
      totalTopics <= 0 ? 0.0 : (studiedTopics / totalTopics).clamp(0.0, 1.0);

  /// Quiz accuracy fraction in `[0.0, 1.0]` for this domain.
  double get quizAccuracy =>
      quizAnswered <= 0 ? 0.0 : (quizCorrect / quizAnswered).clamp(0.0, 1.0);

  /// Combined mastery score in `[0.0, 1.0]`.
  ///
  /// Study completion contributes 40% and quiz accuracy contributes 60% once
  /// at least one question in the domain has been answered.
  double get masteryScore {
    if (quizAnswered == 0) {
      return (studyRatio * 0.4).clamp(0.0, 1.0);
    }
    return ((studyRatio * 0.4) + (quizAccuracy * 0.6)).clamp(0.0, 1.0);
  }

  /// Rounded mastery percentage in `[0, 100]`.
  int get masteryPercentage => (masteryScore * 100).round();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CategoryMastery &&
        other.domain.id == domain.id &&
        other.totalTopics == totalTopics &&
        other.studiedTopics == studiedTopics &&
        other.quizAnswered == quizAnswered &&
        other.quizCorrect == quizCorrect;
  }

  @override
  int get hashCode => Object.hash(
        domain.id,
        totalTopics,
        studiedTopics,
        quizAnswered,
        quizCorrect,
      );
}

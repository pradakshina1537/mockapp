import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/data/quiz_questions_part_one.dart';
import 'package:mockapp/data/quiz_questions_part_three.dart';
import 'package:mockapp/data/quiz_questions_part_two.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/quiz_question.dart';

/// Complete offline bank of 84 [QuizQuestion] items spanning all 10 heritage
/// categories, both multiple-choice and true/false types, and all 3
/// difficulty tiers with explanations.
final List<QuizQuestion> quizQuestions = List<QuizQuestion>.unmodifiable(
  <QuizQuestion>[
    ...quizQuestionsPartOne,
    ...quizQuestionsPartTwo,
    ...quizQuestionsPartThree,
  ],
);

/// Returns all offline questions linked to [topicId].
List<QuizQuestion> questionsForTopic(String topicId) {
  return quizQuestions
      .where((QuizQuestion q) => q.topicId == topicId)
      .toList(growable: false);
}

/// Returns all offline questions belonging to topics in [region].
List<QuizQuestion> questionsForRegion(String region) {
  final Set<String> matchingTopicIds = topicsForRegion(region)
      .map((HeritageTopic topic) => topic.id)
      .toSet();
  return quizQuestions
      .where((QuizQuestion q) => matchingTopicIds.contains(q.topicId))
      .toList(growable: false);
}

/// Returns all offline questions matching [difficulty].
List<QuizQuestion> questionsByDifficulty(QuizDifficulty difficulty) {
  return quizQuestions
      .where((QuizQuestion q) => q.difficulty == difficulty)
      .toList(growable: false);
}

/// Returns all offline questions matching [type].
List<QuizQuestion> questionsByType(QuizQuestionType type) {
  return quizQuestions
      .where((QuizQuestion q) => q.type == type)
      .toList(growable: false);
}

/// Filters offline questions by optional [region], [topicId], [difficulty], and
/// [type].
List<QuizQuestion> filterQuizQuestions({
  String? region,
  String? topicId,
  QuizDifficulty? difficulty,
  QuizQuestionType? type,
}) {
  final Set<String>? regionTopicIds = region == null
      ? null
      : topicsForRegion(region).map((HeritageTopic t) => t.id).toSet();

  return quizQuestions.where((QuizQuestion q) {
    if (regionTopicIds != null && !regionTopicIds.contains(q.topicId)) {
      return false;
    }
    if (topicId != null && q.topicId != topicId) {
      return false;
    }
    if (difficulty != null && q.difficulty != difficulty) {
      return false;
    }
    if (type != null && q.type != type) {
      return false;
    }
    return true;
  }).toList(growable: false);
}

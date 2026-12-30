import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/quiz_question.dart';

void main() {
  group('quiz_questions_data integrity', () {
    test('contains exactly 84 offline questions balanced across types and difficulties', () {
      expect(quizQuestions.length, 84);
      expect(questionsByType(QuizQuestionType.multipleChoice).length, 42);
      expect(questionsByType(QuizQuestionType.trueFalse).length, 42);
      expect(questionsByDifficulty(QuizDifficulty.easy).length, 28);
      expect(questionsByDifficulty(QuizDifficulty.medium).length, 28);
      expect(questionsByDifficulty(QuizDifficulty.hard).length, 28);
    });

    test('covers all 10 heritage categories and all 40 curated topics', () {
      final Set<String> validTopicIds =
          heritageTopics.map((HeritageTopic t) => t.id).toSet();
      final Set<String> coveredTopicIds = <String>{};
      final Set<String> questionIds = <String>{};

      for (final QuizQuestion q in quizQuestions) {
        expect(questionIds.add(q.id), isTrue, reason: 'Duplicate ${q.id}');
        expect(validTopicIds.contains(q.topicId), isTrue);
        coveredTopicIds.add(q.topicId);
        expect(q.prompt.trim(), isNotEmpty);
        expect(q.explanation.trim(), isNotEmpty);
        expect(q.correctOptionIndex, greaterThanOrEqualTo(0));
        expect(q.correctOptionIndex, lessThan(q.options.length));

        if (q.type == QuizQuestionType.multipleChoice) {
          expect(q.options.length, 4);
        } else {
          expect(q.options, <String>['True', 'False']);
        }
      }

      expect(coveredTopicIds.length, 40);

      for (final HeritageDomain domain in heritageDomains) {
        final List<QuizQuestion> domainQuestions =
            questionsForRegion(domain.region);
        expect(
          domainQuestions.length,
          greaterThanOrEqualTo(8),
          reason: 'Expected >= 8 questions for ${domain.region}',
        );
      }
    });

    test('filterQuizQuestions combines region, topic, difficulty, and type filters', () {
      final List<QuizQuestion> topicQuestions = questionsForTopic('topic-01');
      expect(topicQuestions.length, 2);

      final List<QuizQuestion> filtered = filterQuizQuestions(
        region: 'South Asia',
        difficulty: QuizDifficulty.easy,
        type: QuizQuestionType.multipleChoice,
      );
      expect(filtered, isNotEmpty);
      for (final QuizQuestion q in filtered) {
        expect(q.difficulty, QuizDifficulty.easy);
        expect(q.type, QuizQuestionType.multipleChoice);
        expect(topicById(q.topicId)?.region, 'South Asia');
      }
    });
  });
}

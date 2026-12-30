import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';

void main() {
  group('QuizQuestion model', () {
    const QuizQuestion mcq = QuizQuestion(
      id: 'q-01',
      topicId: 'topic-01',
      factId: 'fact-01',
      prompt: 'Which mineral pigment produced vibrant blue in Ajanta murals?',
      type: QuizQuestionType.multipleChoice,
      difficulty: QuizDifficulty.medium,
      options: <String>['Lapis lazuli', 'Cinnabar', 'Malachite', 'Yellow ochre'],
      correctOptionIndex: 0,
      explanation: 'Imported lapis lazuli was ground to create ultramarine blue.',
    );

    const QuizQuestion tf = QuizQuestion.trueFalse(
      id: 'q-02',
      topicId: 'topic-01',
      prompt: 'Harappan cities standardized kiln-fired brick ratios.',
      difficulty: QuizDifficulty.easy,
      isTrue: true,
      explanation: 'Bricks commonly followed a 1:2:4 thickness-width-length ratio.',
    );

    test('supports multipleChoice and trueFalse across all difficulties', () {
      expect(QuizDifficulty.values, <QuizDifficulty>[
        QuizDifficulty.easy,
        QuizDifficulty.medium,
        QuizDifficulty.hard,
      ]);
      expect(QuizQuestionType.values, <QuizQuestionType>[
        QuizQuestionType.multipleChoice,
        QuizQuestionType.trueFalse,
      ]);

      expect(mcq.correctAnswer, 'Lapis lazuli');
      expect(mcq.isCorrectSelection(0), isTrue);
      expect(mcq.isCorrectSelection(2), isFalse);
      expect(mcq.isCorrectSelection(null), isFalse);

      expect(tf.type, QuizQuestionType.trueFalse);
      expect(tf.options, <String>['True', 'False']);
      expect(tf.correctOptionIndex, 0);
      expect(tf.correctAnswer, 'True');
    });

    test('round-trips JSON and handles snake_case aliases', () {
      final QuizQuestion restored = QuizQuestion.fromJson(mcq.toJson());
      expect(restored, equals(mcq));
      expect(restored.hashCode, equals(mcq.hashCode));

      final QuizQuestion aliasParsed = QuizQuestion.fromJson(<String, dynamic>{
        'id': 'q-03',
        'topic_id': 'topic-02',
        'prompt': 'Chola bronzes used the lost-wax casting technique.',
        'type': 'true_false',
        'difficulty': 'hard',
        'correct_option_index': 0,
        'explanation': 'Madhuchishta Vidhana is described in Shilpa Shastras.',
      });

      expect(aliasParsed.type, QuizQuestionType.trueFalse);
      expect(aliasParsed.difficulty, QuizDifficulty.hard);
      expect(aliasParsed.options, <String>['True', 'False']);
      expect(aliasParsed.topicId, 'topic-02');
    });
  });

  group('QuizAttempt model', () {
    final DateTime started = DateTime.utc(2026, 12, 30, 10, 0);
    final DateTime completed = DateTime.utc(2026, 12, 30, 10, 4);

    final QuizAttempt timedAttempt = QuizAttempt(
      id: 'attempt-01',
      mode: QuizMode.timed,
      difficulty: QuizDifficulty.hard,
      topicIds: const <String>['topic-01', 'topic-02'],
      answers: const <QuizAnswer>[
        QuizAnswer(
          questionId: 'q-01',
          selectedOptionIndex: 0,
          isCorrect: true,
          timeSpentSeconds: 18,
        ),
        QuizAnswer(
          questionId: 'q-02',
          selectedOptionIndex: 1,
          isCorrect: false,
          timeSpentSeconds: 24,
        ),
        QuizAnswer(
          questionId: 'q-03',
          selectedOptionIndex: null,
          isCorrect: false,
          timeSpentSeconds: 15,
        ),
      ],
      startedAt: started,
      completedAt: completed,
      timeLimitSeconds: 300,
      elapsedSeconds: 240,
    );

    test('computes counts, accuracy, completion, and mistakenQuestionIds', () {
      expect(QuizMode.values, <QuizMode>[
        QuizMode.practice,
        QuizMode.timed,
        QuizMode.mistakeReview,
      ]);

      expect(timedAttempt.totalQuestions, 3);
      expect(timedAttempt.correctCount, 1);
      expect(timedAttempt.incorrectCount, 2);
      expect(timedAttempt.accuracy, closeTo(1 / 3, 1e-9));
      expect(timedAttempt.isCompleted, isTrue);
      expect(timedAttempt.mistakenQuestionIds, <String>['q-02', 'q-03']);
    });

    test('round-trips JSON and parses practice/timed/mistakeReview mode aliases', () {
      final QuizAttempt restored = QuizAttempt.fromJson(timedAttempt.toJson());
      expect(restored, equals(timedAttempt));
      expect(restored.hashCode, equals(timedAttempt.hashCode));

      final QuizAttempt reviewAttempt = QuizAttempt.fromJson(<String, dynamic>{
        'id': 'attempt-02',
        'mode': 'mistake_review',
        'topic_ids': <String>['topic-01'],
        'answers': <Map<String, dynamic>>[],
        'started_at': started.toIso8601String(),
      });

      expect(reviewAttempt.mode, QuizMode.mistakeReview);
      expect(reviewAttempt.difficulty, isNull);
      expect(reviewAttempt.isCompleted, isFalse);
      expect(reviewAttempt.accuracy, 0.0);
    });
  });
}

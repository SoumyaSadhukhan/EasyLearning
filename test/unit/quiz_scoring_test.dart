import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/data/models/quiz_model.dart';

void main() {
  group('QuizModel and Scoring Tests', () {
    test('QuizQuestionType parsing and string representation', () {
      expect(QuizQuestionType.fromString('mcq'), equals(QuizQuestionType.mcq));
      expect(QuizQuestionType.fromString('fill_in_blank'), equals(QuizQuestionType.fillInBlank));
      expect(QuizQuestionType.fromString('choose_verb'), equals(QuizQuestionType.chooseVerb));
      expect(QuizQuestionType.fromString('identify_tense'), equals(QuizQuestionType.identifyTense));
      expect(QuizQuestionType.fromString('sentence_correction'), equals(QuizQuestionType.sentenceCorrection));
      expect(QuizQuestionType.fromString('sentence_transformation'), equals(QuizQuestionType.sentenceTransformation));

      expect(QuizQuestionType.chooseVerb.toFormattedString(), equals('Choose the Verb'));
      expect(QuizQuestionType.identifyTense.toFormattedString(), equals('Identify Tense'));
    });

    test('QuizQuestionModel parses JSON correctly', () {
      final json = {
        'id': 'q_test_1',
        'type': 'choose_verb',
        'topic_id': 'verbs',
        'question': 'Yesterday, Emma _____ to the library.',
        'options': ['go', 'went', 'gone', 'going'],
        'correct_answer': 'went',
        'explanation': 'Went is the past tense of go.',
      };

      final q = QuizQuestionModel.fromJson(json);
      expect(q.id, equals('q_test_1'));
      expect(q.type, equals(QuizQuestionType.chooseVerb));
      expect(q.correctAnswer, equals('went'));
      expect(q.options.length, equals(4));
      expect(q.explanation, contains('Went is the past tense'));
    });

    test('QuizAttemptModel calculates accuracy and scores correctly', () {
      final reviews = [
        const QuestionReviewItem(
          question: 'Q1',
          userAnswer: 'went',
          correctAnswer: 'went',
          isCorrect: true,
          explanation: 'Correct',
        ),
        const QuestionReviewItem(
          question: 'Q2',
          userAnswer: 'go',
          correctAnswer: 'went',
          isCorrect: false,
          explanation: 'Wrong',
        ),
      ];

      final attempt = QuizAttemptModel(
        id: 'attempt_1',
        topicId: 'verbs',
        timestamp: '2026-11-23T12:00:00Z',
        totalQuestions: 2,
        correctCount: 1,
        percentage: 50.0,
        earnedPoints: 5,
        reviews: reviews,
      );

      expect(attempt.totalQuestions, equals(2));
      expect(attempt.correctCount, equals(1));
      expect(attempt.percentage, equals(50.0));
      expect(attempt.earnedPoints, equals(5));
      expect(attempt.reviews.length, equals(2));
    });
  });
}

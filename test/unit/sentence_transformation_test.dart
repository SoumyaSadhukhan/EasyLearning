import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/logic/engine/sentence_parser.dart';
import 'package:easy_learning/logic/engine/sentence_transformation_engine.dart';
import 'package:easy_learning/logic/engine/verb_helper.dart';
import 'package:easy_learning/logic/providers/transformation_provider.dart';

void main() {
  late VerbHelper verbHelper;
  late SentenceParser parser;
  late SentenceTransformationEngine engine;

  setUp(() {
    verbHelper = VerbHelper();
    parser = SentenceParser(verbHelper: verbHelper);
    engine = SentenceTransformationEngine(parser: parser, verbHelper: verbHelper);
  });

  group('SentenceParser Tests', () {
    test('Parses affirmative simple sentence', () {
      final parsed = parser.parse('I eat an apple.');
      expect(parsed, isNotNull);
      expect(parsed!.subject, equals('I'));
      expect(parsed.verb.v1, equals('eat'));
      expect(parsed.remainder, equals('an apple'));
      expect(parsed.isNegative, isFalse);
      expect(parsed.isInterrogative, isFalse);
    });

    test('Parses continuous sentence with auxiliary', () {
      final parsed = parser.parse('She is playing the piano.');
      expect(parsed, isNotNull);
      expect(parsed!.subject, equals('She'));
      expect(parsed.verb.v1, equals('play'));
      expect(parsed.remainder, equals('the piano'));
    });

    test('Detects negative sentence', () {
      final parsed = parser.parse('They do not watch TV.');
      expect(parsed, isNotNull);
      expect(parsed!.isNegative, isTrue);
      expect(parsed.subject, equals('They'));
      expect(parsed.verb.v1, equals('watch'));
    });
  });

  group('SentenceTransformationEngine Tests', () {
    test('Transforms Simple Present to Simple Past', () {
      final result = engine.transform(
        inputSentence: 'I eat an apple.',
        targetTenseId: 'simple_past',
      );
      expect(result.transformedSentence, equals('I ate an apple.'));
      expect(result.highlightedTokens.any((t) => t.text.trim() == 'ate' && t.isChanged), isTrue);
    });

    test('Transforms Simple Present to Present Continuous', () {
      final result = engine.transform(
        inputSentence: 'She plays the piano.',
        targetTenseId: 'present_continuous',
      );
      expect(result.transformedSentence, equals('She is playing the piano.'));
    });

    test('Transforms Simple Present to Simple Future', () {
      final result = engine.transform(
        inputSentence: 'They read books.',
        targetTenseId: 'simple_future',
      );
      expect(result.transformedSentence, equals('They will read books.'));
    });

    test('Transforms Simple Present to Present Perfect', () {
      final result = engine.transform(
        inputSentence: 'He writes a letter.',
        targetTenseId: 'present_perfect',
      );
      expect(result.transformedSentence, equals('He has written a letter.'));
    });

    test('Transforms to Past Perfect', () {
      final result = engine.transform(
        inputSentence: 'We run in the park.',
        targetTenseId: 'past_perfect',
      );
      expect(result.transformedSentence, equals('We had run in the park.'));
    });

    test('Transforms to Future Continuous', () {
      final result = engine.transform(
        inputSentence: 'I read a book.',
        targetTenseId: 'future_continuous',
      );
      expect(result.transformedSentence, equals('I will be reading a book.'));
    });

    test('Evaluates child answer correctly with punctuation and case insensitivity', () {
      final evalCorrect = engine.checkChildAnswer(
        inputSentence: 'I eat an apple.',
        targetTenseId: 'simple_past',
        childAnswer: 'i ate an apple', // lowercase and no period
      );
      expect(evalCorrect.isCorrect, isTrue);

      final evalWrong = engine.checkChildAnswer(
        inputSentence: 'I eat an apple.',
        targetTenseId: 'simple_past',
        childAnswer: 'I eated an apple.', // invalid irregular form
      );
      expect(evalWrong.isCorrect, isFalse);
      expect(evalWrong.expectedSentence, equals('I ate an apple.'));
    });
  });

  group('100+ Verbs Transformations', () {
    test('Transforms irregular verb: bite (bite -> bit -> has bitten)', () {
      final past = engine.transform(
        inputSentence: 'The puppy bites the toy.',
        targetTenseId: 'simple_past',
      );
      expect(past.transformedSentence, equals('The puppy bit the toy.'));

      final perfect = engine.transform(
        inputSentence: 'The puppy bites the toy.',
        targetTenseId: 'present_perfect',
      );
      expect(perfect.transformedSentence, equals('The puppy has bitten the toy.'));
    });

    test('Transforms irregular verb: freeze (freeze -> froze -> will have frozen)', () {
      final past = engine.transform(
        inputSentence: 'Water freezes quickly.',
        targetTenseId: 'simple_past',
      );
      expect(past.transformedSentence, equals('Water froze quickly.'));

      final futurePerf = engine.transform(
        inputSentence: 'Water freezes quickly.',
        targetTenseId: 'future_perfect',
      );
      expect(futurePerf.transformedSentence, equals('Water will have frozen quickly.'));
    });

    test('Transforms irregular verb: fall (fall -> fell -> had fallen)', () {
      final pastPerf = engine.transform(
        inputSentence: 'Leaves fall from trees.',
        targetTenseId: 'past_perfect',
      );
      expect(pastPerf.transformedSentence, equals('Leaves had fallen from trees.'));
    });

    test('Transforms irregular verb: catch (catch -> caught -> was catching)', () {
      final pastCont = engine.transform(
        inputSentence: 'She catches the ball.',
        targetTenseId: 'past_continuous',
      );
      expect(pastCont.transformedSentence, equals('She was catching the ball.'));
    });

    test('Transforms irregular verb: win (win -> won -> will win)', () {
      final fut = engine.transform(
        inputSentence: 'The champion wins the trophy.',
        targetTenseId: 'simple_future',
      );
      expect(fut.transformedSentence, equals('The champion will win the trophy.'));
    });
  });

  group('Two-Step Tense Matrix & TransformationProvider Tests', () {
    test('calculateTenseId accurately maps all 12 combinations', () {
      expect(TransformationProvider.calculateTenseId('Present', 'Simple'), equals('simple_present'));
      expect(TransformationProvider.calculateTenseId('Present', 'Continuous'), equals('present_continuous'));
      expect(TransformationProvider.calculateTenseId('Present', 'Perfect'), equals('present_perfect'));
      expect(TransformationProvider.calculateTenseId('Present', 'Perfect Continuous'), equals('present_perfect_continuous'));

      expect(TransformationProvider.calculateTenseId('Past', 'Simple'), equals('simple_past'));
      expect(TransformationProvider.calculateTenseId('Past', 'Continuous'), equals('past_continuous'));
      expect(TransformationProvider.calculateTenseId('Past', 'Perfect'), equals('past_perfect'));
      expect(TransformationProvider.calculateTenseId('Past', 'Perfect Continuous'), equals('past_perfect_continuous'));

      expect(TransformationProvider.calculateTenseId('Future', 'Simple'), equals('simple_future'));
      expect(TransformationProvider.calculateTenseId('Future', 'Continuous'), equals('future_continuous'));
      expect(TransformationProvider.calculateTenseId('Future', 'Perfect'), equals('future_perfect'));
      expect(TransformationProvider.calculateTenseId('Future', 'Perfect Continuous'), equals('future_perfect_continuous'));
    });

    test('parsePeriodAndAspect extracts period and aspect from tense id', () {
      final (p1, a1) = TransformationProvider.parsePeriodAndAspect('past_perfect');
      expect(p1, equals('Past'));
      expect(a1, equals('Perfect'));

      final (p2, a2) = TransformationProvider.parsePeriodAndAspect('future_continuous');
      expect(p2, equals('Future'));
      expect(a2, equals('Continuous'));

      final (p3, a3) = TransformationProvider.parsePeriodAndAspect('simple_present');
      expect(p3, equals('Present'));
      expect(a3, equals('Simple'));
    });

    test('TransformationProvider changes state when period and aspect are changed', () {
      final provider = TransformationProvider(engine: engine);
      expect(provider.selectedPeriod, equals('Present'));

      provider.setInputSentence('The cat climbs the tree.');
      provider.setPeriod('Past');
      expect(provider.selectedPeriod, equals('Past'));
      expect(provider.targetTenseId, equals('past_continuous'));
      expect(provider.currentResult?.transformedSentence, equals('The cat was climbing the tree.'));

      provider.setAspect('Simple');
      expect(provider.targetTenseId, equals('simple_past'));
      expect(provider.currentResult?.transformedSentence, equals('The cat climbed the tree.'));

      provider.setPeriod('Future');
      expect(provider.targetTenseId, equals('simple_future'));
      expect(provider.currentResult?.transformedSentence, equals('The cat will climb the tree.'));
    });
  });
}

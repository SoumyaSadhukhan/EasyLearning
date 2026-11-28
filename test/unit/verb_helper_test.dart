import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/logic/engine/sentence_parser.dart';
import 'package:easy_learning/logic/engine/verb_helper.dart';

void main() {
  late VerbHelper verbHelper;
  late SentenceParser parser;

  setUp(() {
    verbHelper = VerbHelper();
    parser = SentenceParser(verbHelper: verbHelper);
  });

  group('VerbHelper Conjugation and Lemmatization Tests', () {
    test('Finds irregular verb across all 5 forms', () {
      // Base: go
      final v1 = verbHelper.findVerb('go');
      expect(v1, isNotNull);
      expect(v1!.v1, equals('go'));
      expect(v1.v2, equals('went'));
      expect(v1.v3, equals('gone'));
      expect(v1.vIng, equals('going'));
      expect(v1.vS, equals('goes'));
      expect(v1.isRegular, isFalse);

      // Lookup by past tense 'went'
      final v2 = verbHelper.findVerb('went');
      expect(v2, isNotNull);
      expect(v2!.v1, equals('go'));

      // Lookup by participle 'gone'
      final v3 = verbHelper.findVerb('gone');
      expect(v3, isNotNull);
      expect(v3!.v1, equals('go'));

      // Lookup by gerund 'going'
      final vIng = verbHelper.findVerb('going');
      expect(vIng, isNotNull);
      expect(vIng!.v1, equals('go'));

      // Lookup by 3rd person singular 'goes'
      final vS = verbHelper.findVerb('goes');
      expect(vS, isNotNull);
      expect(vS!.v1, equals('go'));
    });

    test('Finds regular verb "play" and "watch"', () {
      final play = verbHelper.findVerb('play');
      expect(play, isNotNull);
      expect(play!.v2, equals('played'));
      expect(play.v3, equals('played'));
      expect(play.vIng, equals('playing'));
      expect(play.vS, equals('plays'));
      expect(play.isRegular, isTrue);

      final watch = verbHelper.findVerb('watched');
      expect(watch, isNotNull);
      expect(watch!.v1, equals('watch'));
      expect(watch.vS, equals('watches'));
    });

    test('Checks third person singular subjects via ParsedSentence', () {
      final pHe = parser.parse('He runs.')!;
      expect(pHe.isThirdPersonSingular, isTrue);

      final pShe = parser.parse('She sings.')!;
      expect(pShe.isThirdPersonSingular, isTrue);

      final pCat = parser.parse('The cat sleeps.')!;
      expect(pCat.isThirdPersonSingular, isTrue);

      final pI = parser.parse('I run.')!;
      expect(pI.isThirdPersonSingular, isFalse);
      expect(pI.isFirstPersonSingular, isTrue);

      final pThey = parser.parse('They dance.')!;
      expect(pThey.isThirdPersonSingular, isFalse);
      expect(pThey.isPlural, isTrue);
    });
  });
}

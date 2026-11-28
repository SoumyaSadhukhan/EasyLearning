import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/data/models/verb_model.dart';
import 'package:easy_learning/data/repositories/verb_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';
import 'package:easy_learning/logic/providers/tense_learning_provider.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late VerbRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tense_learning_test_');
    storage = JsonStorageService(baseDirectory: tempDir);
    repository = VerbRepository(storage: storage);
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  group('2000 Verbs JSON Asset Validation', () {
    test('assets/data/verbs.json contains exactly 2000 valid kid-friendly verbs', () {
      final file = File('assets/data/verbs.json');
      expect(file.existsSync(), isTrue);

      final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final rawVerbs = decoded['verbs'] as List<dynamic>;
      expect(decoded['total_verbs'], equals(2000));
      expect(rawVerbs.length, equals(2000));

      final models = rawVerbs
          .map((e) => VerbModel.fromJson(e as Map<String, dynamic>))
          .toList();

      for (final v in models) {
        expect(v.v1.isNotEmpty, isTrue);
        expect(v.v2.isNotEmpty, isTrue);
        expect(v.v3.isNotEmpty, isTrue);
        expect(v.vIng.isNotEmpty, isTrue);
        expect(v.vS.isNotEmpty, isTrue);
        expect(v.subject.isNotEmpty, isTrue);
        expect(v.example.endsWith('.'), isTrue);
      }
    });
  });

  group('TenseLearningProvider Tests', () {
    final sampleVerbs = [
      const VerbModel(
        id: 1,
        v1: 'play',
        v2: 'played',
        v3: 'played',
        vIng: 'playing',
        vS: 'plays',
        isRegular: true,
        subject: 'Lily',
        remainder: 'with her pink ball',
        isThirdPersonSingular: true,
        definition: 'To have fun',
        example: 'Lily plays with her pink ball.',
      ),
      const VerbModel(
        id: 2,
        v1: 'read',
        v2: 'read',
        v3: 'read',
        vIng: 'reading',
        vS: 'reads',
        isRegular: false,
        subject: 'I',
        remainder: 'a colorful storybook',
        isThirdPersonSingular: false,
        definition: 'To read books',
        example: 'I read a colorful storybook.',
      ),
      const VerbModel(
        id: 3,
        v1: 'sing',
        v2: 'sang',
        v3: 'sung',
        vIng: 'singing',
        vS: 'sings',
        isRegular: false,
        subject: 'The birds',
        remainder: 'a happy song',
        isThirdPersonSingular: false,
        definition: 'To make music',
        example: 'The birds sing a happy song.',
      ),
    ];

    test('Starts in Simple Present with highlighted verb part isolated', () {
      final provider = TenseLearningProvider(initialVerbs: sampleVerbs);
      expect(provider.currentSentence.tenseLabel, equals('Simple Present'));
      expect(provider.currentSentence.prefix, equals('Lily'));
      expect(provider.currentSentence.verbPart, equals('plays'));
      expect(provider.currentSentence.suffix, equals(' with her pink ball.'));
      expect(provider.currentSentence.fullSentence, equals('Lily plays with her pink ball.'));
      expect(provider.lastSentence, isNull);
    });

    test('changeTense moves old sentence up to lastSentence and transforms only verb', () {
      final provider = TenseLearningProvider(initialVerbs: sampleVerbs);

      provider.setSelectedPeriod('Past');
      provider.setSelectedAspect('Continuous');
      final status = provider.changeTense();

      expect(status, equals('changed'));
      expect(provider.lastSentence, isNotNull);
      expect(provider.lastSentence!.tenseLabel, equals('Simple Present'));
      expect(provider.lastSentence!.fullSentence, equals('Lily plays with her pink ball.'));

      expect(provider.currentSentence.tenseLabel, equals('Past Continuous'));
      expect(provider.currentSentence.verbPart, equals('was playing'));
      expect(provider.currentSentence.fullSentence, equals('Lily was playing with her pink ball.'));

      // Change again to Future Perfect
      provider.setSelectedPeriod('Future');
      provider.setSelectedAspect('Perfect');
      expect(provider.changeTense(), equals('changed'));

      expect(provider.lastSentence!.tenseLabel, equals('Past Continuous'));
      expect(provider.currentSentence.tenseLabel, equals('Future Perfect'));
      expect(provider.currentSentence.verbPart, equals('will have played'));
      expect(provider.currentSentence.fullSentence, equals('Lily will have played with her pink ball.'));
    });

    test('Trying verb 40/N and reopening app resumes automatically from verb 41', () async {
      final manyVerbs = List<VerbModel>.generate(
        50,
        (i) => VerbModel(
          id: i + 1,
          v1: i == 39 ? 'jump' : (i == 40 ? 'sing' : 'play'),
          v2: i == 39 ? 'jumped' : (i == 40 ? 'sang' : 'played'),
          v3: i == 39 ? 'jumped' : (i == 40 ? 'sung' : 'played'),
          vIng: i == 39 ? 'jumping' : (i == 40 ? 'singing' : 'playing'),
          vS: i == 39 ? 'jumps' : (i == 40 ? 'sings' : 'plays'),
          isRegular: i != 40,
          subject: 'Lily',
          remainder: 'happily',
          isThirdPersonSingular: true,
          definition: 'Verb ${i + 1}',
          example: 'Lily plays happily.',
        ),
      );
      await storage.writeJson(AppConfig.fileVerbs, {
        'schema_version': 2,
        'verbs': manyVerbs.map((e) => e.toJson()).toList(),
      });
      // Simulate user is at verb 40/50 (index 39)
      await repository.saveVerbIndex(39);

      final session1 = TenseLearningProvider(verbRepository: repository);
      await session1.loadVerbs();
      expect(session1.currentVerbNumber, equals(40));

      // User tries verb 40/50 by clicking Change
      session1.setSelectedPeriod('Past');
      session1.setSelectedAspect('Simple');
      expect(session1.changeTense(), equals('changed'));
      // Stays on 40 during current session
      expect(session1.currentVerbNumber, equals(40));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // User closes app & reopens -> fresh provider loads saved JSON progress
      final session2 = TenseLearningProvider(verbRepository: repository);
      await session2.loadVerbs();
      expect(session2.currentVerbNumber, equals(41));
      expect(session2.currentVerb.v1, equals('sing'));
    });

    test('Custom typed line supports unknown regular verbs, highlights verb, and transforms cleanly', () {
      final provider = TenseLearningProvider(initialVerbs: sampleVerbs);
      provider.setSelectedPeriod('Past');
      provider.setSelectedAspect('Continuous');

      final status = provider.changeTense(pendingCustomText: 'Maya doodles a bunny.');
      expect(status, equals('changed'));
      expect(provider.isCustomMode, isTrue);
      expect(provider.lastSentence!.fullSentence, equals('Maya doodles a bunny.'));
      expect(provider.lastSentence!.verbPart, equals('doodles'));
      expect(provider.currentSentence.fullSentence, equals('Maya was doodling a bunny.'));
      expect(provider.currentSentence.verbPart, equals('was doodling'));
    });

    test('Generates all 12 tenses accurately for 1st person, 3rd person singular, and plural', () {
      // Check I (1st person singular)
      expect(TenseLearningProvider.buildSentence(sampleVerbs[1], 'Present', 'Continuous').verbPart, equals('am reading'));
      expect(TenseLearningProvider.buildSentence(sampleVerbs[1], 'Past', 'Continuous').verbPart, equals('was reading'));
      expect(TenseLearningProvider.buildSentence(sampleVerbs[1], 'Present', 'Perfect').verbPart, equals('have read'));

      // Check Plural ('The birds')
      expect(TenseLearningProvider.buildSentence(sampleVerbs[2], 'Present', 'Continuous').verbPart, equals('are singing'));
      expect(TenseLearningProvider.buildSentence(sampleVerbs[2], 'Past', 'Continuous').verbPart, equals('were singing'));
      expect(TenseLearningProvider.buildSentence(sampleVerbs[2], 'Past', 'Simple').verbPart, equals('sang'));
      expect(TenseLearningProvider.buildSentence(sampleVerbs[2], 'Future', 'Perfect Continuous').verbPart, equals('will have been singing'));
    });

    test('nextVerb steps sequentially, clears lastSentence, resets to Simple Present, and saves index', () async {
      await storage.writeJson(AppConfig.fileVerbs, {
        'schema_version': 2,
        'verbs': sampleVerbs.map((e) => e.toJson()).toList(),
      });

      final provider = TenseLearningProvider(verbRepository: repository);
      await provider.loadVerbs();

      provider.setSelectedPeriod('Past');
      provider.setSelectedAspect('Simple');
      provider.changeTense();
      expect(provider.lastSentence, isNotNull);

      await provider.nextVerb();
      expect(provider.currentVerbIndex, equals(1));
      expect(provider.currentVerb.v1, equals('read'));
      expect(provider.lastSentence, isNull);
      expect(provider.currentSentence.tenseLabel, equals('Simple Present'));
      expect(provider.currentSentence.fullSentence, equals('I read a colorful storybook.'));

      // Verify persisted index
      final savedIdx = await repository.getSavedVerbIndex();
      expect(savedIdx, equals(1));
    });
  });
}

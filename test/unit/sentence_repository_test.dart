import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/data/models/sentence_model.dart';
import 'package:easy_learning/data/repositories/sentence_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late SentenceRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sentences_test_');
    storage = JsonStorageService(baseDirectory: tempDir);
    repository = SentenceRepository(storage: storage);

    // Seed mock sentences data
    await storage.writeJson(AppConfig.fileSentences, {
      'schema_version': 1,
      'total_sentences': 3,
      'categories': ['All', 'Daily Routines', 'Animals & Pets', 'My Sentences'],
      'sentences': [
        {
          'id': 's1',
          'sentence': 'I brush my teeth every morning.',
          'category': 'Daily Routines',
          'base_tense': 'simple_present',
          'subject': 'I',
          'verb': 'brush',
          'type': 'affirmative',
          'is_custom': false,
        },
        {
          'id': 's2',
          'sentence': 'She washes her face with warm water.',
          'category': 'Daily Routines',
          'base_tense': 'simple_present',
          'subject': 'She',
          'verb': 'wash',
          'type': 'affirmative',
          'is_custom': false,
        },
        {
          'id': 's3',
          'sentence': 'The clever cat climbs the tall tree.',
          'category': 'Animals & Pets',
          'base_tense': 'simple_present',
          'subject': 'The clever cat',
          'verb': 'climb',
          'type': 'affirmative',
          'is_custom': false,
        },
      ],
    });
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  group('SentenceRepository Tests', () {
    test('Loads all sentences when category is null or All', () async {
      final all = await repository.getSentences();
      expect(all.length, equals(3));

      final allCategory = await repository.getSentences(category: 'All');
      expect(allCategory.length, equals(3));
    });

    test('Filters sentences by category', () async {
      final routines = await repository.getSentences(category: 'Daily Routines');
      expect(routines.length, equals(2));
      expect(routines.every((s) => s.category == 'Daily Routines'), isTrue);

      final animals = await repository.getSentences(category: 'Animals & Pets');
      expect(animals.length, equals(1));
      expect(animals.first.verb, equals('climb'));
    });

    test('Retrieves categories list', () async {
      final cats = await repository.getCategories();
      expect(cats.contains('Daily Routines'), isTrue);
      expect(cats.contains('Animals & Pets'), isTrue);
    });

    test('Adds custom sentence and persists it', () async {
      const custom = TransformationSentenceModel(
        id: 'custom_101',
        sentence: 'I read an interesting grammar guide.',
        category: 'My Sentences',
        baseTense: 'simple_present',
        subject: 'I',
        verb: 'read',
        type: 'affirmative',
        isCustom: true,
      );

      await repository.addCustomSentence(custom);

      final mySentences = await repository.getSentences(category: 'My Sentences');
      expect(mySentences.length, equals(1));
      expect(mySentences.first.id, equals('custom_101'));
      expect(mySentences.first.isCustom, isTrue);

      final found = await repository.findById('custom_101');
      expect(found, isNotNull);
      expect(found!.sentence, equals('I read an interesting grammar guide.'));
    });

    test('Deletes custom sentence by id', () async {
      const custom = TransformationSentenceModel(
        id: 'custom_102',
        sentence: 'We build a wonderful treehouse.',
        category: 'My Sentences',
        baseTense: 'simple_present',
        subject: 'We',
        verb: 'build',
        type: 'affirmative',
        isCustom: true,
      );

      await repository.addCustomSentence(custom);
      expect((await repository.getSentences(category: 'My Sentences')).length, equals(1));

      await repository.deleteCustomSentence('custom_102');
      expect((await repository.getSentences(category: 'My Sentences')).length, equals(0));
    });
  });
}

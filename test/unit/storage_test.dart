import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('storage_test_');
    storage = JsonStorageService(baseDirectory: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('JsonStorageService Tests', () {
    test('Writes and reads JSON file correctly with atomic safety', () async {
      const fileName = 'test_data.json';
      final payload = {
        'title': 'EasyLearning Unit Test',
        'points': 100,
        'is_active': true,
        'items': ['noun', 'verb', 'adjective'],
      };

      await storage.writeJson(fileName, payload);

      final exists = await storage.fileExists(fileName);
      expect(exists, isTrue);

      final readData = await storage.readJson(fileName);
      expect(readData['title'], equals('EasyLearning Unit Test'));
      expect(readData['points'], equals(100));
      expect(readData['is_active'], isTrue);
      expect(readData['items'], equals(['noun', 'verb', 'adjective']));
    });

    test('Updates existing JSON file and creates backup (.bak)', () async {
      const fileName = 'test_backup.json';
      final initial = {'score': 50};
      await storage.writeJson(fileName, initial);

      final updated = {'score': 100};
      await storage.writeJson(fileName, updated);

      final readData = await storage.readJson(fileName);
      expect(readData['score'], equals(100));

      final bakFile = File('${tempDir.path}/$fileName.bak');
      expect(await bakFile.exists(), isTrue);
    });

    test('Recovers from corrupted file using backup (.bak) fallback', () async {
      const fileName = 'corrupted.json';
      final original = {'status': 'healthy_backup'};
      await storage.writeJson(fileName, original);

      // Trigger second write so that backup contains 'healthy_backup'
      final intermediate = {'status': 'healthy_backup_v2'};
      await storage.writeJson(fileName, intermediate);

      // Deliberately corrupt primary file
      final primaryFile = File('${tempDir.path}/$fileName');
      await primaryFile.writeAsString('{ invalid_json_corrupted!!!');

      // Reading should recover using .bak
      final recovered = await storage.readJson(fileName);
      expect(recovered['status'], equals('healthy_backup'));
    });

    test('Deletes file cleanly', () async {
      const fileName = 'to_delete.json';
      await storage.writeJson(fileName, {'key': 'val'});
      expect(await storage.fileExists(fileName), isTrue);

      await storage.deleteJson(fileName);
      expect(await storage.fileExists(fileName), isFalse);
    });
  });
}

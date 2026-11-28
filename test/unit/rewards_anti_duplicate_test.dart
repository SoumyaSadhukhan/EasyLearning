import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/data/repositories/reward_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late RewardRepository rewardRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('rewards_test_');
    storage = JsonStorageService(baseDirectory: tempDir);

    // Bootstrap initial rewards file
    await storage.writeJson(AppConfig.fileRewards, {
      'schema_version': 1,
      'current_balance': 0,
      'lifetime_earned': 0,
      'transactions': [],
    });

    rewardRepository = RewardRepository(storage: storage);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('RewardRepository Anti-Duplicate Guard Tests', () {
    test('Awards points on first transaction with sourceId', () async {
      final success = await rewardRepository.awardPoints(
        points: 10,
        reason: 'Lesson Completed: Nouns',
        sourceId: 'lesson_nouns',
      );

      expect(success, isTrue);

      final balance = await rewardRepository.getBalance();
      expect(balance, equals(10));

      final txs = await rewardRepository.getTransactions();
      expect(txs.length, equals(1));
      expect(txs.first.sourceId, equals('lesson_nouns'));
      expect(txs.first.points, equals(10));
    });

    test('Strictly rejects duplicate transaction with identical sourceId', () async {
      const sourceId = 'lesson_nouns_unique_1';

      // First call succeeds
      final firstSuccess = await rewardRepository.awardPoints(
        points: 10,
        reason: 'Lesson Completed: Nouns',
        sourceId: sourceId,
      );
      expect(firstSuccess, isTrue);

      // Duplicate call with same sourceId MUST be rejected
      final duplicateSuccess = await rewardRepository.awardPoints(
        points: 10,
        reason: 'Lesson Completed: Nouns (Duplicate)',
        sourceId: sourceId,
      );
      expect(duplicateSuccess, isFalse);

      // Balance must NOT increase
      final balance = await rewardRepository.getBalance();
      expect(balance, equals(10));

      // Transaction count must remain 1
      final txs = await rewardRepository.getTransactions();
      expect(txs.length, equals(1));
    });
  });
}

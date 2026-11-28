import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/data/repositories/task_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late TaskRepository taskRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('task_test_');
    storage = JsonStorageService(baseDirectory: tempDir);

    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    await storage.writeJson(AppConfig.fileDailyTasks, {
      'schema_version': 1,
      'date': today,
      'all_completed': false,
      'completion_bonus_claimed': false,
      'tasks': [
        {
          'id': 'task_1',
          'title': 'Tense Explorer',
          'description': 'Answer 5 tense quiz questions correctly',
          'target_count': 5,
          'current_count': 0,
          'points_reward': 20,
          'is_completed': false,
          'type': 'quiz_tenses'
        },
        {
          'id': 'task_2',
          'title': 'Magic Sentence Maker',
          'description': 'Complete 3 sentence transformations',
          'target_count': 3,
          'current_count': 0,
          'points_reward': 20,
          'is_completed': false,
          'type': 'transformation'
        }
      ]
    });

    taskRepository = TaskRepository(storage: storage);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('TaskRepository Daily Tasks Tests', () {
    test('Loads daily tasks and increments progress', () async {
      final initialTasks = await taskRepository.getDailyTasks();
      expect(initialTasks.length, equals(2));
      expect(initialTasks.first.currentCount, equals(0));

      final updatedTasks = await taskRepository.incrementTaskProgress(
        'quiz_tenses',
        amount: 3,
      );

      final task1 = updatedTasks.firstWhere((t) => t.type == 'quiz_tenses');
      expect(task1.currentCount, equals(3));
      expect(task1.isCompleted, isFalse);
    });

    test('Marks task completed when target count is reached', () async {
      final updatedTasks = await taskRepository.incrementTaskProgress(
        'quiz_tenses',
        amount: 5,
      );

      final task1 = updatedTasks.firstWhere((t) => t.type == 'quiz_tenses');
      expect(task1.currentCount, equals(5));
      expect(task1.isCompleted, isTrue);
    });

    test('Claims daily completion bonus only when all tasks are complete', () async {
      // Not all completed yet
      final prematureClaim = await taskRepository.claimDailyCompletionBonus();
      expect(prematureClaim, isFalse);

      // Complete both tasks
      await taskRepository.incrementTaskProgress('quiz_tenses', amount: 5);
      await taskRepository.incrementTaskProgress('transformation', amount: 3);

      final claimSuccess = await taskRepository.claimDailyCompletionBonus();
      expect(claimSuccess, isTrue);

      // Duplicate claim must be rejected
      final duplicateClaim = await taskRepository.claimDailyCompletionBonus();
      expect(duplicateClaim, isFalse);
    });
  });
}

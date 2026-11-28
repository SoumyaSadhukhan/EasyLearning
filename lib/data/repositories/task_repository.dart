import '../../core/config/app_config.dart';
import '../models/task_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing daily grammar quests and persistent achievements.
class TaskRepository {
  final JsonStorageService storage;

  TaskRepository({required this.storage});

  /// Retrieves daily tasks, auto-refreshing for a new day if date has passed.
  Future<List<DailyTaskModel>> getDailyTasks() async {
    final data = await storage.readJson(AppConfig.fileDailyTasks);
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final taskDate = data['date'] as String? ?? '';

    if (taskDate != today) {
      // Refresh tasks for the new calendar day
      final refreshed = _generateFreshDailyTasks(today);
      await storage.writeJson(AppConfig.fileDailyTasks, refreshed);
      final list = refreshed['tasks'] as List<dynamic>;
      return list
          .map((t) => DailyTaskModel.fromJson(t as Map<String, dynamic>))
          .toList();
    }

    final list = data['tasks'] as List<dynamic>? ?? [];
    return list
        .map((t) => DailyTaskModel.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  /// Increments progress towards a specific task type (e.g., 'quiz_tenses', 'transformation', 'lesson_read', 'quiz_verbs').
  Future<List<DailyTaskModel>> incrementTaskProgress(
    String taskType, {
    int amount = 1,
  }) async {
    final tasks = await getDailyTasks();
    bool modified = false;

    final updatedTasks = tasks.map((task) {
      if (task.type == taskType && !task.isCompleted) {
        final newCount = (task.currentCount + amount).clamp(0, task.targetCount);
        final completed = newCount >= task.targetCount;
        modified = true;
        return task.copyWith(
          currentCount: newCount,
          isCompleted: completed,
        );
      }
      return task;
    }).toList();

    if (modified) {
      final allCompleted = updatedTasks.every((t) => t.isCompleted);
      final data = await storage.readJson(AppConfig.fileDailyTasks);
      data['all_completed'] = allCompleted;
      data['tasks'] = updatedTasks.map((t) => t.toJson()).toList();
      await storage.writeJson(AppConfig.fileDailyTasks, data);
    }

    return updatedTasks;
  }

  /// Claims daily completion bonus (30 points).
  Future<bool> claimDailyCompletionBonus() async {
    final data = await storage.readJson(AppConfig.fileDailyTasks);
    final allCompleted = data['all_completed'] as bool? ?? false;
    final bonusClaimed = data['completion_bonus_claimed'] as bool? ?? false;

    if (allCompleted && !bonusClaimed) {
      data['completion_bonus_claimed'] = true;
      await storage.writeJson(AppConfig.fileDailyTasks, data);
      return true;
    }
    return false;
  }

  /// Retrieves list of achievements.
  Future<List<AchievementModel>> getAchievements() async {
    final data = await storage.readJson(AppConfig.fileAchievements);
    final list = data['achievements'] as List<dynamic>? ?? [];
    return list
        .map((a) => AchievementModel.fromJson(a as Map<String, dynamic>))
        .toList();
  }

  /// Updates progress for an achievement by ID and unlocks it if target reached.
  Future<bool> updateAchievementProgress(String achievementId, int progressValue) async {
    final data = await storage.readJson(AppConfig.fileAchievements);
    final list = (data['achievements'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    bool justUnlocked = false;

    for (var i = 0; i < list.length; i++) {
      if (list[i]['id'] == achievementId) {
        final target = list[i]['target_value'] as int? ?? 1;
        final alreadyUnlocked = list[i]['is_unlocked'] as bool? ?? false;

        list[i]['current_value'] = progressValue;

        if (progressValue >= target && !alreadyUnlocked) {
          list[i]['is_unlocked'] = true;
          list[i]['unlocked_at'] = DateTime.now().toUtc().toIso8601String();
          justUnlocked = true;
        }
        break;
      }
    }

    if (justUnlocked) {
      final unlockedCount = list.where((a) => a['is_unlocked'] == true).length;
      data['unlocked_count'] = unlockedCount;
    }
    data['achievements'] = list;
    await storage.writeJson(AppConfig.fileAchievements, data);

    return justUnlocked;
  }

  Map<String, dynamic> _generateFreshDailyTasks(String date) {
    return {
      'schema_version': AppConfig.currentSchemaVersion,
      'date': date,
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
        },
        {
          'id': 'task_3',
          'title': 'Grammar Star',
          'description': 'Read and complete 1 grammar lesson',
          'target_count': 1,
          'current_count': 0,
          'points_reward': 20,
          'is_completed': false,
          'type': 'lesson_read'
        },
        {
          'id': 'task_4',
          'title': 'Verb Champion',
          'description': 'Solve 5 verb identification questions',
          'target_count': 5,
          'current_count': 0,
          'points_reward': 20,
          'is_completed': false,
          'type': 'quiz_verbs'
        }
      ]
    };
  }
}

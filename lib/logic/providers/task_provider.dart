import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import 'user_provider.dart';

/// Provider managing daily tasks and achievement badges.
class TaskProvider extends ChangeNotifier {
  final TaskRepository taskRepository;

  List<DailyTaskModel> _dailyTasks = [];
  List<DailyTaskModel> get dailyTasks => _dailyTasks;

  List<AchievementModel> _achievements = [];
  List<AchievementModel> get achievements => _achievements;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isBonusClaimed = false;
  bool get isBonusClaimed => _isBonusClaimed;

  bool get areAllTasksCompleted =>
      _dailyTasks.isNotEmpty && _dailyTasks.every((t) => t.isCompleted);

  TaskProvider({required this.taskRepository});

  Future<void> loadTasksAndAchievements() async {
    _isLoading = true;
    notifyListeners();

    try {
      _dailyTasks = await taskRepository.getDailyTasks();
      _achievements = await taskRepository.getAchievements();
    } catch (e) {
      debugPrint('[TaskProvider] Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Increments progress towards a task and automatically awards points upon completion.
  Future<void> incrementTaskProgress(
    String taskType, {
    int amount = 1,
    UserProvider? userProvider,
  }) async {
    try {
      final updated = await taskRepository.incrementTaskProgress(
        taskType,
        amount: amount,
      );

      // Check if any task newly completed and award points
      for (final t in updated) {
        final previous = _dailyTasks.firstWhere(
          (old) => old.id == t.id,
          orElse: () => t,
        );

        if (t.isCompleted && !previous.isCompleted && userProvider != null) {
          await userProvider.awardPoints(
            points: t.pointsReward,
            reason: 'Daily task completed: ${t.title}',
            sourceId: 'daily_task_${t.id}_${DateTime.now().toUtc().toIso8601String().substring(0, 10)}',
          );
        }
      }

      _dailyTasks = updated;
      notifyListeners();
    } catch (e) {
      debugPrint('[TaskProvider] Error updating task progress: $e');
    }
  }

  /// Claims daily 30 point completion bonus.
  Future<bool> claimDailyBonus(UserProvider userProvider) async {
    if (!areAllTasksCompleted || _isBonusClaimed) return false;

    final success = await taskRepository.claimDailyCompletionBonus();
    if (success) {
      _isBonusClaimed = true;
      final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      await userProvider.awardPoints(
        points: AppConstants.pointsDailyCompletionBonus,
        reason: 'Daily all-tasks completion bonus!',
        sourceId: 'daily_bonus_$today',
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> updateAchievement(String achievementId, int value) async {
    try {
      final unlocked = await taskRepository.updateAchievementProgress(
        achievementId,
        value,
      );
      if (unlocked) {
        _achievements = await taskRepository.getAchievements();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[TaskProvider] Error updating achievement: $e');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../logic/providers/task_provider.dart';
import '../../logic/providers/user_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/progress_bar.dart';
import '../widgets/reward_dialog.dart';

/// Screen listing daily learning quests with progress bars and bonus point claiming.
class DailyTasksScreen extends StatelessWidget {
  const DailyTasksScreen({super.key});

  IconData _getTaskIcon(String type) {
    switch (type) {
      case 'quiz_tenses':
        return Icons.history_edu_rounded;
      case 'transformation':
        return Icons.auto_fix_high_rounded;
      case 'lesson_read':
        return Icons.menu_book_rounded;
      case 'quiz_verbs':
        return Icons.directions_run_rounded;
      default:
        return Icons.task_alt_rounded;
    }
  }

  Future<void> _handleClaimBonus(
    BuildContext context,
    TaskProvider taskProvider,
    UserProvider userProvider,
  ) async {
    final success = await taskProvider.claimDailyBonus(userProvider);
    if (success && context.mounted) {
      await RewardDialog.show(
        context,
        pointsEarned: AppConstants.pointsDailyCompletionBonus,
        title: 'Daily Bonus Unlocked!',
        message: 'You completed all 4 daily quests and earned 30 bonus points!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final userProvider = context.watch<UserProvider>();
    final tasks = taskProvider.dailyTasks;
    final allDone = taskProvider.areAllTasksCompleted;
    final bonusClaimed = taskProvider.isBonusClaimed;
    final streak = userProvider.user?.streakDays ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Quests'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Daily Streak Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppConstants.sunnyGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.sunnyYellow.withAlpha(70),
                      offset: const Offset(0, 6),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(60),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$streak Day Streak!',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Complete quests every day to keep your learning streak alive!',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // All Quests Completed Bonus Card
              if (allDone) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8F0),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppConstants.grassGreen.withAlpha(80),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.stars_rounded,
                              color: AppConstants.grassGreen, size: 28),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'All Quests Completed Today!',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        text: bonusClaimed
                            ? 'Bonus Claimed (+30 pts)'
                            : 'Claim +30 Bonus Points!',
                        icon: bonusClaimed
                            ? Icons.check_circle_rounded
                            : Icons.card_giftcard_rounded,
                        gradient: bonusClaimed
                            ? null
                            : AppConstants.greenGradient,
                        backgroundColor:
                            bonusClaimed ? Colors.grey.shade400 : null,
                        onPressed: bonusClaimed
                            ? null
                            : () => _handleClaimBonus(
                                  context,
                                  taskProvider,
                                  userProvider,
                                ),
                        width: double.infinity,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Today's Quests Header
              const Text(
                "Today's Missions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 12),

              // Tasks List
              if (tasks.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('Loading daily quests...'),
                  ),
                )
              else
                ...tasks.map((task) => _buildTaskCard(task)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(DailyTaskModel task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: task.isCompleted
              ? AppConstants.grassGreen.withAlpha(80)
              : Colors.black.withAlpha(15),
          width: task.isCompleted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            offset: const Offset(0, 3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: task.isCompleted
                      ? const Color(0xFFE8F8F0)
                      : AppConstants.primaryBlue.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getTaskIcon(task.type),
                  color: task.isCompleted
                      ? AppConstants.grassGreen
                      : AppConstants.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E6),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppConstants.sunnyYellow.withAlpha(70)),
                ),
                child: Text(
                  '+${task.pointsReward} pts',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD38B00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(
            value: task.progressRatio,
            height: 8,
            gradient: task.isCompleted
                ? AppConstants.greenGradient
                : AppConstants.coralGradient,
            label: '${task.currentCount} / ${task.targetCount} Completed',
            showPercentage: true,
          ),
        ],
      ),
    );
  }
}

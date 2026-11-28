import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../logic/providers/task_provider.dart';
import '../widgets/progress_bar.dart';

/// Screen displaying 8 persistent achievement badges with unlock status and progress.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  IconData _getBadgeIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'star':
        return Icons.star_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'military_tech':
        return Icons.military_tech_rounded;
      case 'auto_fix_high':
        return Icons.auto_fix_high_rounded;
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'diamond':
        return Icons.diamond_rounded;
      case 'workspace_premium':
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final achievements = taskProvider.achievements;
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Badges'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppConstants.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryBlue.withAlpha(70),
                      offset: const Offset(0, 6),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(40),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.military_tech_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Grammar Trophy Room',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$unlockedCount of ${achievements.length} Badges Unlocked',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withAlpha(220),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Badges Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: achievements.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.82,
                ),
                itemBuilder: (context, index) {
                  final badge = achievements[index];
                  return _buildBadgeCard(badge);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeCard(AchievementModel badge) {
    final isUnlocked = badge.isUnlocked;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnlocked
              ? AppConstants.sunnyYellow.withAlpha(90)
              : Colors.black.withAlpha(15),
          width: isUnlocked ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isUnlocked
                ? AppConstants.sunnyYellow.withAlpha(25)
                : Colors.black.withAlpha(8),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Badge Icon Circle
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: isUnlocked ? AppConstants.sunnyGradient : null,
              color: isUnlocked ? null : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnlocked ? _getBadgeIcon(badge.iconName) : Icons.lock_rounded,
              color: isUnlocked ? Colors.white : Colors.grey.shade500,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),

          // Title & Description
          Column(
            children: [
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color:
                      isUnlocked ? AppConstants.textDark : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppConstants.textMuted,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress or Unlocked Status Pill
          if (isUnlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_rounded,
                      size: 14, color: AppConstants.grassGreen),
                  SizedBox(width: 4),
                  Text(
                    'Unlocked',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.grassGreen,
                    ),
                  ),
                ],
              ),
            )
          else
            AppProgressBar(
              value: badge.progressRatio,
              height: 6,
              gradient: AppConstants.coralGradient,
            ),
        ],
      ),
    );
  }
}

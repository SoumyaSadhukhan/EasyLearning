import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/task_provider.dart';
import '../../logic/providers/user_provider.dart';
import '../widgets/mascot_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/stat_badge.dart';
import 'achievements_screen.dart';
import 'daily_tasks_screen.dart';
import 'grammar_screen.dart';
import 'quiz_screen.dart';
import 'rewards_screen.dart';
import 'settings_screen.dart';
import 'tenses_screen.dart';
import 'transformation_screen.dart';

/// Central child-friendly learning dashboard showing progress, quests, and module cards.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUserData();
      context.read<TaskProvider>().loadTasksAndAchievements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final authProvider = context.watch<AuthProvider>();

    final user = userProvider.user;
    final totalPoints = user?.totalPoints ?? 0;
    final streakDays = user?.streakDays ?? 1;
    final levelName = userProvider.levelName;
    final level = userProvider.level;
    final levelProgress = userProvider.levelProgress;

    final completedTasksCount =
        taskProvider.dailyTasks.where((t) => t.isCompleted).length;
    final totalTasksCount = taskProvider.dailyTasks.length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await userProvider.loadUserData();
            await taskProvider.loadTasksAndAchievements();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Greeting & Stat Badges
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppConstants.primaryBlue.withAlpha(30),
                      backgroundImage: const AssetImage('assets/images/logo.png'),
                      onBackgroundImageError: (_, _) {},
                      child: null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, ${authProvider.username}!',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDark,
                            ),
                          ),
                          Text(
                            levelName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Settings Shortcut
                    IconButton(
                      icon: const Icon(Icons.settings_rounded,
                          color: AppConstants.textDark),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stat Badges Row
                Row(
                  children: [
                    Expanded(
                      child: StatBadge(
                        icon: Icons.monetization_on_rounded,
                        iconColor: AppConstants.sunnyYellow,
                        label: 'Points',
                        value: '$totalPoints',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RewardsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatBadge(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: AppConstants.playfulOrange,
                        label: 'Streak',
                        value: '$streakDays Days',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const DailyTasksScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatBadge(
                        icon: Icons.military_tech_rounded,
                        iconColor: AppConstants.accentPurple,
                        label: 'Level',
                        value: 'Lvl $level',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AchievementsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Level Progress Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black.withAlpha(15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        offset: const Offset(0, 3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.trending_up_rounded,
                                  color: AppConstants.primaryBlue, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                levelName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppConstants.textDark,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '$totalPoints XP',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppConstants.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AppProgressBar(
                        value: levelProgress,
                        height: 12,
                        gradient: AppConstants.heroGradient,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Level $level of 6 • Keep practicing to advance!',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppConstants.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Daily Quests Banner
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DailyTasksScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppConstants.playfulOrange.withAlpha(80)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppConstants.playfulOrange.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.assignment_turned_in_rounded,
                            color: AppConstants.playfulOrange,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Daily Quests',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFFC2410C),
                                    ),
                                  ),
                                  Text(
                                    '$completedTasksCount / $totalTasksCount Done',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              AppProgressBar(
                                value: totalTasksCount > 0
                                    ? completedTasksCount / totalTasksCount
                                    : 0.0,
                                height: 8,
                                gradient: AppConstants.coralGradient,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 14, color: AppConstants.playfulOrange),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Cheerful Mascot Motivating Card
                const MascotCard(
                  title: 'Grammar Magic Time!',
                  subtitle:
                      'Master all 12 English tenses and transform sentences with a single tap!',
                  icon: Icons.auto_awesome_rounded,
                ),
                const SizedBox(height: 24),

                // Learning Hub Section Header
                const Text(
                  'Explore Grammar Worlds',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
                const SizedBox(height: 14),

                // 2x2 Grid of Main Feature Cards
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.95,
                  children: [
                    _buildHubCard(
                      context,
                      title: 'Grammar Topics',
                      subtitle: '8 Parts of Speech',
                      icon: Icons.menu_book_rounded,
                      color: AppConstants.primaryBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const GrammarScreen(),
                          ),
                        );
                      },
                    ),
                    _buildHubCard(
                      context,
                      title: 'All 12 Tenses',
                      subtitle: 'Present, Past, Future',
                      icon: Icons.history_edu_rounded,
                      color: AppConstants.accentPurple,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TensesScreen(),
                          ),
                        );
                      },
                    ),
                    _buildHubCard(
                      context,
                      title: 'Magic Transformer',
                      subtitle: 'Sentence Converter',
                      icon: Icons.transform_rounded,
                      color: AppConstants.grassGreen,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TransformationScreen(),
                          ),
                        );
                      },
                    ),
                    _buildHubCard(
                      context,
                      title: 'Fun Quizzes',
                      subtitle: '6 Question Types',
                      icon: Icons.quiz_rounded,
                      color: AppConstants.playfulOrange,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const QuizScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Bottom Shortcuts Row (Badges, Rewards, Tasks)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildShortcutButton(
                      context,
                      icon: Icons.emoji_events_rounded,
                      label: 'Badges',
                      color: AppConstants.sunnyYellow,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AchievementsScreen(),
                          ),
                        );
                      },
                    ),
                    _buildShortcutButton(
                      context,
                      icon: Icons.receipt_long_rounded,
                      label: 'Coin Ledger',
                      color: AppConstants.grassGreen,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RewardsScreen(),
                          ),
                        );
                      },
                    ),
                    _buildShortcutButton(
                      context,
                      icon: Icons.task_alt_rounded,
                      label: 'Quests',
                      color: AppConstants.primaryBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DailyTasksScreen(),
                          ),
                        );
                      },
                    ),
                    _buildShortcutButton(
                      context,
                      icon: Icons.settings_rounded,
                      label: 'Settings',
                      color: AppConstants.accentPurple,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withAlpha(50), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(25),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppConstants.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppConstants.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

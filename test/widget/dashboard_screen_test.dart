import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/core/theme/app_theme.dart';
import 'package:easy_learning/data/repositories/auth_repository.dart';
import 'package:easy_learning/data/repositories/reward_repository.dart';
import 'package:easy_learning/data/repositories/task_repository.dart';
import 'package:easy_learning/data/repositories/user_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';
import 'package:easy_learning/logic/providers/auth_provider.dart';
import 'package:easy_learning/logic/providers/task_provider.dart';
import 'package:easy_learning/logic/providers/user_provider.dart';
import 'package:easy_learning/ui/screens/dashboard_screen.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late AuthRepository authRepository;
  late UserRepository userRepository;
  late RewardRepository rewardRepository;
  late TaskRepository taskRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('widget_dash_test_');
    storage = JsonStorageService(baseDirectory: tempDir);

    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);

    await storage.writeJson(AppConfig.fileAuth, {
      'schema_version': 1,
      'username': 'student',
      'password_hash': 'abc',
      'salt': 'def',
      'iterations': 10000,
      'is_logged_in': true,
    });

    await storage.writeJson(AppConfig.fileUser, {
      'schema_version': 1,
      'username': 'student',
      'display_name': 'Young Explorer',
      'avatar_id': 'avatar_1',
      'level': 2,
      'total_points': 150,
      'streak_days': 3,
      'last_active_date': today,
    });

    await storage.writeJson(AppConfig.fileRewards, {
      'schema_version': 1,
      'current_balance': 150,
      'lifetime_earned': 150,
      'transactions': [],
    });

    await storage.writeJson(AppConfig.fileDailyTasks, {
      'schema_version': 1,
      'date': today,
      'all_completed': false,
      'completion_bonus_claimed': false,
      'tasks': [
        {
          'id': 'task_1',
          'title': 'Tense Explorer',
          'description': 'Answer 5 tense questions',
          'target_count': 5,
          'current_count': 2,
          'points_reward': 20,
          'is_completed': false,
          'type': 'quiz_tenses'
        }
      ]
    });

    await storage.writeJson(AppConfig.fileAchievements, {
      'schema_version': 1,
      'unlocked_count': 1,
      'achievements': []
    });

    authRepository = AuthRepository(storage: storage);
    userRepository = UserRepository(storage: storage);
    rewardRepository = RewardRepository(storage: storage);
    taskRepository = TaskRepository(storage: storage);
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  testWidgets('DashboardScreen renders user stats and learning hub cards',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(authRepository: authRepository);
    final userProvider = UserProvider(
      userRepository: userRepository,
      rewardRepository: rewardRepository,
    );
    final taskProvider = TaskProvider(taskRepository: taskRepository);

    await tester.runAsync(() async {
      await authProvider.loadSession();
      await userProvider.loadUserData();
      await taskProvider.loadTasksAndAchievements();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: userProvider),
          ChangeNotifierProvider.value(value: taskProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DashboardScreen(),
        ),
      ),
    );

    await tester.runAsync(() async {
      await tester.pump();
      await Future.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    });

    // Verify User Greeting & Badges
    expect(find.text('Hi, student!'), findsOneWidget);
    expect(find.text('Word Explorer'), findsWidgets);
    expect(find.text('150'), findsOneWidget);
    expect(find.text('3 Days'), findsOneWidget);

    // Verify 4 Main Feature Cards
    expect(find.text('Grammar Topics'), findsOneWidget);
    expect(find.text('All 12 Tenses'), findsOneWidget);
    expect(find.text('Magic Transformer'), findsOneWidget);
    expect(find.text('Fun Quizzes'), findsOneWidget);
  });
}

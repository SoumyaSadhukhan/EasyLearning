import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:easy_learning/core/config/app_config.dart';
import 'package:easy_learning/core/theme/app_theme.dart';
import 'package:easy_learning/data/repositories/auth_repository.dart';
import 'package:easy_learning/data/repositories/reward_repository.dart';
import 'package:easy_learning/data/repositories/user_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';
import 'package:easy_learning/logic/providers/auth_provider.dart';
import 'package:easy_learning/logic/providers/user_provider.dart';
import 'package:easy_learning/ui/screens/auth_screen.dart';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;
  late AuthRepository authRepository;
  late UserRepository userRepository;
  late RewardRepository rewardRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('widget_auth_test_');
    storage = JsonStorageService(baseDirectory: tempDir);

    // Bootstrap auth file
    await storage.writeJson(AppConfig.fileAuth, {
      'schema_version': 1,
      'username': 'student',
      'password_hash': '',
      'salt': '',
      'iterations': 10000,
      'is_logged_in': false,
    });

    // Bootstrap user and rewards files
    await storage.writeJson(AppConfig.fileUser, {
      'schema_version': 1,
      'username': 'student',
      'display_name': 'Young Explorer',
      'avatar_id': 'avatar_1',
      'level': 1,
      'total_points': 0,
      'streak_days': 1,
      'last_active_date': '2026-11-23',
    });

    await storage.writeJson(AppConfig.fileRewards, {
      'schema_version': 1,
      'current_balance': 0,
      'lifetime_earned': 0,
      'transactions': [],
    });

    authRepository = AuthRepository(storage: storage);
    userRepository = UserRepository(storage: storage);
    rewardRepository = RewardRepository(storage: storage);
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  testWidgets('AuthScreen renders all essential UI controls and quick fill',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(authRepository: authRepository);
    final userProvider = UserProvider(
      userRepository: userRepository,
      rewardRepository: rewardRepository,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: userProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AuthScreen(),
        ),
      ),
    );

    // Check title and labels
    expect(find.text('Easy Learning'), findsOneWidget);
    expect(find.text('Offline English Grammar Adventure'), findsOneWidget);
    expect(find.text('Quick Fill: student / easy123'), findsOneWidget);
    expect(find.text('Start Learning!'), findsOneWidget);
    expect(find.text('100% Offline & Private'), findsOneWidget);

    // Verify Quick Fill action
    await tester.tap(find.text('Quick Fill: student / easy123'));
    await tester.pump();

    expect(find.text('student'), findsWidgets);
  });
}

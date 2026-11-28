import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:easy_learning/logic/engine/sentence_transformation_engine.dart';
import 'package:easy_learning/logic/engine/verb_helper.dart';
import 'package:easy_learning/logic/providers/task_provider.dart';
import 'package:easy_learning/logic/providers/transformation_provider.dart';
import 'package:easy_learning/logic/providers/user_provider.dart';
import 'package:easy_learning/data/repositories/task_repository.dart';
import 'package:easy_learning/data/repositories/user_repository.dart';
import 'package:easy_learning/data/repositories/reward_repository.dart';
import 'package:easy_learning/data/storage/json_storage_service.dart';
import 'package:easy_learning/ui/screens/transformation_screen.dart';
import 'dart:io';

void main() {
  late Directory tempDir;
  late JsonStorageService storage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('widget_trans_test_');
    storage = JsonStorageService(baseDirectory: tempDir);
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  testWidgets('TransformationScreen renders 2-step tense selectors and transforms sentence',
      (WidgetTester tester) async {
    final engine = SentenceTransformationEngine(verbHelper: VerbHelper());
    final transProvider = TransformationProvider(engine: engine);
    final userRepo = UserRepository(storage: storage);
    final rewardRepo = RewardRepository(storage: storage);
    final taskRepo = TaskRepository(storage: storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TransformationProvider>.value(value: transProvider),
          ChangeNotifierProvider(create: (_) => UserProvider(userRepository: userRepo, rewardRepository: rewardRepo)),
          ChangeNotifierProvider(create: (_) => TaskProvider(taskRepository: taskRepo)),
        ],
        child: const MaterialApp(
          home: TransformationScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title & Hero
    expect(find.text('Magic Transformer'), findsOneWidget);
    expect(find.text('Sentence Magic Lab'), findsOneWidget);

    // Verify 2-step period selectors
    expect(find.text('Present'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Future'), findsOneWidget);

    // Verify aspect chips
    expect(find.text('Simple'), findsOneWidget);
    expect(find.text('Continuous'), findsOneWidget);
    expect(find.text('Perfect'), findsOneWidget);
    expect(find.text('Perfect Continuous'), findsOneWidget);

    // Initial state: Present + Continuous = Present Continuous
    expect(find.textContaining('Present Continuous'), findsWidgets);

    // Tap 'Past'
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(transProvider.selectedPeriod, equals('Past'));

    // Tap 'Simple'
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(transProvider.selectedAspect, equals('Simple'));
    expect(transProvider.targetTenseId, equals('simple_past'));

    // Verify practice challenge card and buttons
    expect(find.text('Your Turn to Try!'), findsOneWidget);
    expect(find.text('Check My Answer'), findsOneWidget);

    // Verify exactly 2 Pronounce speaker buttons exist
    expect(find.byTooltip('Pronounce starting sentence (Indian English)'), findsOneWidget);
    expect(find.byTooltip('Pronounce transformed sentence (Indian English)'), findsOneWidget);

    // Tap starting sentence pronounce button
    await tester.tap(find.byTooltip('Pronounce starting sentence (Indian English)'));
    await tester.pump();

    // Scroll to and tap transformed sentence pronounce button
    await tester.ensureVisible(find.byTooltip('Pronounce transformed sentence (Indian English)'));
    await tester.tap(find.byTooltip('Pronounce transformed sentence (Indian English)'));
    await tester.pump();
  });
}

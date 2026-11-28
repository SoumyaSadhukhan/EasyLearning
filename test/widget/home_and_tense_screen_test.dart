import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:easy_learning/core/theme/app_theme.dart';
import 'package:easy_learning/data/models/verb_model.dart';
import 'package:easy_learning/logic/providers/tense_learning_provider.dart';
import 'package:easy_learning/ui/screens/home_screen.dart';
import 'package:easy_learning/ui/screens/tense_screen.dart';

void main() {
  final sampleVerbs = [
    const VerbModel(
      id: 1,
      v1: 'play',
      v2: 'played',
      v3: 'played',
      vIng: 'playing',
      vS: 'plays',
      isRegular: true,
      subject: 'Lily',
      remainder: 'with her pink ball',
      isThirdPersonSingular: true,
      definition: 'To have fun',
      example: 'Lily plays with her pink ball.',
    ),
    const VerbModel(
      id: 2,
      v1: 'eat',
      v2: 'ate',
      v3: 'eaten',
      vIng: 'eating',
      vS: 'eats',
      isRegular: false,
      subject: 'Maya',
      remainder: 'a sweet red apple',
      isThirdPersonSingular: true,
      definition: 'To eat food',
      example: 'Maya eats a sweet red apple.',
    ),
  ];

  testWidgets('HomeScreen displays Easy Learning and single Tense box that opens TenseScreen',
      (WidgetTester tester) async {
    final provider = TenseLearningProvider(initialVerbs: sampleVerbs);

    await tester.pumpWidget(
      ChangeNotifierProvider<TenseLearningProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    expect(find.text('Easy Learning'), findsOneWidget);
    expect(find.text('Tense'), findsOneWidget);
    expect(find.text('Verb 1 of 2'), findsOneWidget);

    await tester.tap(find.text('Tense'));
    await tester.pumpAndSettle();

    expect(find.byType(TenseScreen), findsOneWidget);
    expect(find.text('Simple Present'), findsOneWidget);
    expect(find.text('plays', findRichText: true), findsOneWidget);
    expect(find.text('Next Verb'), findsOneWidget);
  });

  testWidgets('TenseScreen changes verb, moves old sentence up with both sound buttons, and advances Next Verb',
      (WidgetTester tester) async {
    final provider = TenseLearningProvider(initialVerbs: sampleVerbs);

    await tester.pumpWidget(
      ChangeNotifierProvider<TenseLearningProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TenseScreen(),
        ),
      ),
    );

    // Initially only 1 sound button (for Simple Present) and no Last History
    expect(find.byTooltip('Pronounce current sentence'), findsOneWidget);
    expect(find.byTooltip('Pronounce last sentence'), findsNothing);
    expect(find.text('1 / 2'), findsOneWidget);

    // Tap Change (defaults to Past + Simple -> Simple Past)
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    // Now Last History moved up AND Current shows Past Simple, BOTH have sound options and highlighted verbs!
    expect(find.text('Last • Simple Present'), findsOneWidget);
    expect(find.text('Simple Past'), findsOneWidget);
    expect(find.text('plays', findRichText: true), findsOneWidget);
    expect(find.text('played', findRichText: true), findsOneWidget);
    expect(find.byTooltip('Pronounce last sentence'), findsOneWidget);
    expect(find.byTooltip('Pronounce current sentence'), findsOneWidget);

    // Tap both sound buttons cleanly
    await tester.tap(find.byTooltip('Pronounce last sentence'));
    await tester.pump();
    await tester.tap(find.byTooltip('Pronounce current sentence'));
    await tester.pump();

    // Select Future + Continuous via the 2 dropdowns and click Change
    await tester.ensureVisible(find.text('Past'));
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Future').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simple'));
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuous').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Change'));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    expect(find.text('Last • Simple Past'), findsOneWidget);
    expect(find.text('Future Continuous'), findsOneWidget);
    expect(find.text('will be playing', findRichText: true), findsOneWidget);

    // Tap bottom Next Verb button
    await tester.tap(find.text('Next Verb'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.byTooltip('Pronounce last sentence'), findsNothing);
    expect(find.text('Simple Present'), findsOneWidget);
    expect(find.text('eats', findRichText: true), findsOneWidget);

    // Directly type a new custom line, select Past Continuous, tap Change, and pronounce both
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Maya doodles a unicorn.');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Change'));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    expect(find.text('Last • Simple Present'), findsOneWidget);
    expect(find.text('My Line • Future Continuous'), findsOneWidget);
    expect(find.text('doodles', findRichText: true), findsOneWidget);
    expect(find.text('will be doodling', findRichText: true), findsOneWidget);
    expect(find.byTooltip('Pronounce last sentence'), findsOneWidget);
    expect(find.byTooltip('Pronounce current sentence'), findsOneWidget);

    await tester.tap(find.byTooltip('Pronounce current sentence'));
    await tester.pump();
  });
}

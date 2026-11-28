import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/verb_repository.dart';
import 'data/storage/storage_manager.dart';
import 'logic/providers/tense_learning_provider.dart';
import 'ui/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local JSON storage and bootstrap assets
  await StorageManager.instance.initialize();
  final storage = StorageManager.instance.storage;
  final verbRepository = VerbRepository(storage: storage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              TenseLearningProvider(verbRepository: verbRepository)..loadVerbs(),
        ),
      ],
      child: const EasyLearningApp(),
    ),
  );
}

class EasyLearningApp extends StatelessWidget {
  const EasyLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy Learning',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}

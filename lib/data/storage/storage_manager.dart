import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/config/app_config.dart';
import 'json_storage_service.dart';

/// Centralized manager orchestrating first-launch asset unpacking,
/// local file storage, schema validation, and migrations.
class StorageManager {
  static StorageManager? _instance;
  static StorageManager get instance => _instance ??= StorageManager._();

  StorageManager._();

  JsonStorageService? _storageService;
  JsonStorageService get storage => _storageService!;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initializes the local storage environment.
  /// Accepts an optional [overrideDirectory] for unit/integration testing.
  Future<void> initialize({Directory? overrideDirectory}) async {
    final Directory baseDir;
    if (overrideDirectory != null) {
      baseDir = overrideDirectory;
    } else {
      final appDocsDir = await getApplicationDocumentsDirectory();
      baseDir = Directory('${appDocsDir.path}/easylearning_data');
    }

    if (!await baseDir.exists()) {
      await baseDir.create(recursive: true);
    }

    _storageService = JsonStorageService(baseDirectory: baseDir);

    // Bootstrap files from bundled assets if not already present in writable storage
    await _bootstrapInitialFiles();

    // Run schema migrations if needed
    await _checkAndMigrateSchemas();

    _isInitialized = true;
  }

  /// Copies default JSON assets into writable storage on first run
  /// and refreshes educational verb curriculum if the bundled dataset expanded.
  Future<void> _bootstrapInitialFiles() async {
    for (final fileName in AppConfig.allJsonFiles) {
      final exists = await _storageService!.fileExists(fileName);
      if (!exists) {
        Map<String, dynamic>? data;

        // Try reading from Flutter asset bundle
        try {
          final assetContent = await rootBundle.loadString('assets/data/$fileName');
          final dynamic decoded = jsonDecode(assetContent);
          if (decoded is Map<String, dynamic>) {
            data = decoded;
          }
        } catch (_) {
          // If asset loading fails (e.g., during headless unit tests), fallback to built-in default
          data = _getDefaultFallbackContent(fileName);
        }

        data ??= _getDefaultFallbackContent(fileName);
        await _storageService!.writeJson(fileName, data, createBackup: false);
      } else if (fileName == AppConfig.fileVerbs) {
        try {
          final diskData = await _storageService!.readJson(fileName);
          final diskVerbs = diskData['verbs'] as List<dynamic>? ?? [];
          final diskSchema = diskData['schema_version'] as int? ?? 1;

          final assetContent = await rootBundle.loadString('assets/data/$fileName');
          final dynamic decoded = jsonDecode(assetContent);
          if (decoded is Map<String, dynamic>) {
            final assetVerbs = decoded['verbs'] as List<dynamic>? ?? [];
            if (diskSchema < AppConfig.currentSchemaVersion ||
                assetVerbs.length > diskVerbs.length) {
              await _storageService!.writeJson(fileName, decoded, createBackup: false);
            }
          }
        } catch (_) {
          // Keep disk file untouched during tests without bundled asset bundle
        }
      }
    }
  }

  /// Validates schema versions and runs migrations if necessary.
  Future<void> _checkAndMigrateSchemas() async {
    for (final fileName in AppConfig.allJsonFiles) {
      try {
        final data = await _storageService!.readJson(fileName);
        final fileSchema = data['schema_version'] as int? ?? 1;

        if (fileSchema < AppConfig.currentSchemaVersion) {
          final migrated = _migrateFile(fileName, data, fileSchema, AppConfig.currentSchemaVersion);
          await _storageService!.writeJson(fileName, migrated);
        }
      } catch (e) {
        // Log migration error
      }
    }
  }

  Map<String, dynamic> _migrateFile(
    String fileName,
    Map<String, dynamic> data,
    int oldVersion,
    int newVersion,
  ) {
    final updated = Map<String, dynamic>.from(data);
    updated['schema_version'] = newVersion;
    // Example migration hook for future versions:
    // if (oldVersion == 1 && newVersion == 2) { ... }
    return updated;
  }

  /// Returns emergency programmatic default structures if assets are unavailable.
  Map<String, dynamic> _getDefaultFallbackContent(String fileName) {
    final timestamp = DateTime.now().toUtc().toIso8601String();
    switch (fileName) {
      case AppConfig.fileAuth:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'username': AppConfig.defaultUsername,
          'password_hash': '', // Initialized on first auth service check
          'salt': '',
          'iterations': AppConfig.pbkdf2Iterations,
          'is_logged_in': false,
          'last_login_at': null,
        };
      case AppConfig.fileUser:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'username': AppConfig.defaultUsername,
          'display_name': 'Young Learner',
          'avatar_id': 'avatar_owl',
          'level': 1,
          'total_points': 0,
          'streak_days': 1,
          'last_active_date': timestamp.substring(0, 10),
          'joined_at': timestamp,
        };
      case AppConfig.fileSettings:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'sound_effects_enabled': true,
          'haptic_feedback_enabled': true,
          'child_friendly_mode': true,
          'font_size_scale': 1.0,
          'app_theme': 'colorful',
          'daily_reminder_enabled': true,
          'last_backup_date': null,
        };
      case AppConfig.fileProgress:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'completed_lessons': <String>[],
          'mastered_topics': <String>[],
          'quiz_attempts': <Map<String, dynamic>>[],
          'topic_scores': <String, dynamic>{},
          'total_quizzes_taken': 0,
          'total_correct_answers': 0,
          'total_questions_attempted': 0,
        };
      case AppConfig.fileRewards:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'current_balance': 0,
          'lifetime_earned': 0,
          'transactions': <Map<String, dynamic>>[],
        };
      case AppConfig.fileDailyTasks:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'date': timestamp.substring(0, 10),
          'all_completed': false,
          'completion_bonus_claimed': false,
          'tasks': <Map<String, dynamic>>[],
        };
      case AppConfig.fileAchievements:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'unlocked_count': 0,
          'achievements': <Map<String, dynamic>>[],
        };
      case AppConfig.fileGrammar:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'topics': <Map<String, dynamic>>[],
        };
      case AppConfig.fileTense:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'tenses': <Map<String, dynamic>>[],
        };
      case AppConfig.fileVerbs:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'verbs': <Map<String, dynamic>>[],
        };
      case AppConfig.fileExamples:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'examples': <Map<String, dynamic>>[],
        };
      case AppConfig.fileQuiz:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'questions': <Map<String, dynamic>>[],
        };
      case AppConfig.fileSentences:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'total_sentences': 0,
          'categories': [
            'All',
            'Daily Routines',
            'Animals & Pets',
            'School & Learning',
            'Sports & Fun',
            'Food & Cooking',
            'Nature & Adventure',
            'Questions & Curiosity',
            'Negatives & Contrasts',
            'My Sentences',
          ],
          'sentences': <Map<String, dynamic>>[],
        };
      case AppConfig.fileTenseProgress:
        return {
          'schema_version': AppConfig.currentSchemaVersion,
          'current_verb_index': 0,
          'updated_at': timestamp,
        };
      default:
        return {'schema_version': AppConfig.currentSchemaVersion};
    }
  }

  /// Resets user-specific data while preserving educational content.
  Future<void> resetUserData() async {
    await _storageService!.writeJson(
      AppConfig.fileUser,
      _getDefaultFallbackContent(AppConfig.fileUser),
    );
    await _storageService!.writeJson(
      AppConfig.fileProgress,
      _getDefaultFallbackContent(AppConfig.fileProgress),
    );
    await _storageService!.writeJson(
      AppConfig.fileRewards,
      _getDefaultFallbackContent(AppConfig.fileRewards),
    );
    await _storageService!.writeJson(
      AppConfig.fileDailyTasks,
      _getDefaultFallbackContent(AppConfig.fileDailyTasks),
    );
    await _storageService!.writeJson(
      AppConfig.fileAchievements,
      _getDefaultFallbackContent(AppConfig.fileAchievements),
    );
  }
}

import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/config/app_config.dart';
import '../../logic/engine/verb_helper.dart';
import '../models/verb_model.dart';
import '../storage/json_storage_service.dart';

/// Repository for retrieving structured irregular and regular verbs (2000+ verbs)
/// and persisting the child's learning progress offline in local JSON.
class VerbRepository {
  final JsonStorageService storage;
  List<VerbModel>? _cachedVerbs;

  VerbRepository({required this.storage});

  Future<List<VerbModel>> getAllVerbs({bool forceRefresh = false}) async {
    if (_cachedVerbs != null && !forceRefresh && _cachedVerbs!.isNotEmpty) {
      return _cachedVerbs!;
    }

    try {
      final data = await storage.readJson(AppConfig.fileVerbs);
      final rawList = data['verbs'] as List<dynamic>? ?? [];
      if (rawList.isNotEmpty) {
        _cachedVerbs = rawList
            .map((v) => VerbModel.fromJson(v as Map<String, dynamic>))
            .toList();
        return _cachedVerbs!;
      }
    } catch (_) {}

    // Fallback to bundled asset directly if local file wasn't populated yet
    try {
      final assetContent =
          await rootBundle.loadString('assets/data/${AppConfig.fileVerbs}');
      final decoded = jsonDecode(assetContent) as Map<String, dynamic>;
      final rawList = decoded['verbs'] as List<dynamic>? ?? [];
      if (rawList.isNotEmpty) {
        _cachedVerbs = rawList
            .map((v) => VerbModel.fromJson(v as Map<String, dynamic>))
            .toList();
        return _cachedVerbs!;
      }
    } catch (_) {}

    // Final built-in emergency fallback
    _cachedVerbs = VerbHelper().allVerbs;
    return _cachedVerbs!;
  }

  /// Searches for a verb by any of its conjugated forms (V1, V2, V3, V-ing, V-s).
  Future<VerbModel?> findVerb(String word) async {
    final cleanWord = word.trim().toLowerCase();
    final verbs = await getAllVerbs();

    for (final v in verbs) {
      if (v.v1.toLowerCase() == cleanWord ||
          v.v2.toLowerCase() == cleanWord ||
          v.v3.toLowerCase() == cleanWord ||
          v.vIng.toLowerCase() == cleanWord ||
          v.vS.toLowerCase() == cleanWord) {
        return v;
      }
    }
    return null;
  }

  /// Reads the saved 0-based index from which the next app launch should resume.
  /// If the user already tried verb #40 (index 39), [resume_verb_index] is 40
  /// so reopening continues directly from verb #41.
  Future<int> getSavedVerbIndex() async {
    try {
      final data = await storage.readJson(AppConfig.fileTenseProgress);
      if (data.containsKey('resume_verb_index')) {
        final resume = data['resume_verb_index'] as int? ?? 0;
        return resume < 0 ? 0 : resume;
      }
      final index = data['current_verb_index'] as int? ?? 0;
      return index < 0 ? 0 : index;
    } catch (_) {
      return 0;
    }
  }

  /// Persists the current 0-based verb index and the next-session resume index in JSON.
  Future<void> saveVerbProgress({
    required int currentIndex,
    required int resumeIndex,
    required bool triedCurrentVerb,
  }) async {
    await storage.writeJson(AppConfig.fileTenseProgress, {
      'schema_version': AppConfig.currentSchemaVersion,
      'current_verb_index': currentIndex < 0 ? 0 : currentIndex,
      'resume_verb_index': resumeIndex < 0 ? 0 : resumeIndex,
      'tried_current_verb': triedCurrentVerb,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Convenience method saving [index] as both current and resume index.
  Future<void> saveVerbIndex(int index) async {
    final safe = index < 0 ? 0 : index;
    await saveVerbProgress(
      currentIndex: safe,
      resumeIndex: safe,
      triedCurrentVerb: false,
    );
  }
}

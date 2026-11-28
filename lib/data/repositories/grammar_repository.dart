import '../../core/config/app_config.dart';
import '../models/grammar_model.dart';
import '../storage/json_storage_service.dart';

/// Repository for reading and retrieving grammar topics and lessons.
class GrammarRepository {
  final JsonStorageService storage;
  List<GrammarTopicModel>? _cachedTopics;

  GrammarRepository({required this.storage});

  Future<List<GrammarTopicModel>> getTopics({bool forceRefresh = false}) async {
    if (_cachedTopics != null && !forceRefresh) {
      return _cachedTopics!;
    }

    final data = await storage.readJson(AppConfig.fileGrammar);
    final rawTopics = data['topics'] as List<dynamic>? ?? [];
    _cachedTopics = rawTopics
        .map((t) => GrammarTopicModel.fromJson(t as Map<String, dynamic>))
        .toList();
    return _cachedTopics!;
  }

  Future<GrammarTopicModel?> getTopicById(String id) async {
    final topics = await getTopics();
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }
}

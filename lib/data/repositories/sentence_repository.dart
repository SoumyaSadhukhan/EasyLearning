import '../../core/config/app_config.dart';
import '../models/sentence_model.dart';
import '../storage/json_storage_service.dart';

/// Repository for reading, filtering, and adding transformation practice sentences.
class SentenceRepository {
  final JsonStorageService storage;

  SentenceRepository({required this.storage});

  /// Retrieves list of practice sentences, optionally filtered by category.
  Future<List<TransformationSentenceModel>> getSentences({String? category}) async {
    final data = await storage.readJson(AppConfig.fileSentences);
    final list = (data['sentences'] as List<dynamic>? ?? [])
        .map((e) => TransformationSentenceModel.fromJson(e as Map<String, dynamic>))
        .toList();

    if (category != null && category.isNotEmpty && category != 'All') {
      return list.where((s) => s.category.toLowerCase() == category.toLowerCase()).toList();
    }
    return list;
  }

  /// Retrieves list of unique categories available.
  Future<List<String>> getCategories() async {
    final data = await storage.readJson(AppConfig.fileSentences);
    final cats = (data['categories'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    if (cats.isEmpty) {
      return [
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
      ];
    }
    return cats;
  }

  /// Adds a custom user sentence and persists it to local JSON.
  Future<void> addCustomSentence(TransformationSentenceModel sentence) async {
    final data = await storage.readJson(AppConfig.fileSentences);
    final sentences = (data['sentences'] as List<dynamic>? ?? [])
        .map((e) => TransformationSentenceModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // Prevent duplicate entries
    sentences.removeWhere((s) =>
        s.id == sentence.id ||
        s.sentence.trim().toLowerCase() == sentence.sentence.trim().toLowerCase());
    sentences.insert(0, sentence);

    data['sentences'] = sentences.map((s) => s.toJson()).toList();
    data['total_sentences'] = sentences.length;

    await storage.writeJson(AppConfig.fileSentences, data);
  }

  /// Deletes a custom sentence by ID.
  Future<void> deleteCustomSentence(String id) async {
    final data = await storage.readJson(AppConfig.fileSentences);
    final sentences = (data['sentences'] as List<dynamic>? ?? [])
        .map((e) => TransformationSentenceModel.fromJson(e as Map<String, dynamic>))
        .toList();

    sentences.removeWhere((s) => s.id == id && s.isCustom);
    data['sentences'] = sentences.map((s) => s.toJson()).toList();
    data['total_sentences'] = sentences.length;

    await storage.writeJson(AppConfig.fileSentences, data);
  }

  /// Finds a sentence by ID.
  Future<TransformationSentenceModel?> findById(String id) async {
    final sentences = await getSentences();
    for (final s in sentences) {
      if (s.id == id) return s;
    }
    return null;
  }
}

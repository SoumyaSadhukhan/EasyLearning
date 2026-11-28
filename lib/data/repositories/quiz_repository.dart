import '../../core/config/app_config.dart';
import '../models/quiz_model.dart';
import '../storage/json_storage_service.dart';

/// Repository for retrieving quiz questions across all 6 question formats.
class QuizRepository {
  final JsonStorageService storage;
  List<QuizQuestionModel>? _cachedQuestions;

  QuizRepository({required this.storage});

  Future<List<QuizQuestionModel>> getAllQuestions({bool forceRefresh = false}) async {
    if (_cachedQuestions != null && !forceRefresh) {
      return _cachedQuestions!;
    }

    final data = await storage.readJson(AppConfig.fileQuiz);
    final rawList = data['questions'] as List<dynamic>? ?? [];
    _cachedQuestions = rawList
        .map((q) => QuizQuestionModel.fromJson(q as Map<String, dynamic>))
        .toList();
    return _cachedQuestions!;
  }

  Future<List<QuizQuestionModel>> getQuestionsByTopic(String topicId) async {
    final all = await getAllQuestions();
    return all.where((q) => q.topicId.toLowerCase() == topicId.toLowerCase()).toList();
  }

  Future<List<QuizQuestionModel>> getQuestionsByType(QuizQuestionType type) async {
    final all = await getAllQuestions();
    return all.where((q) => q.type == type).toList();
  }
}

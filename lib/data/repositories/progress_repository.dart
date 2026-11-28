import '../../core/config/app_config.dart';
import '../models/quiz_model.dart';
import '../models/reward_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing user progress, completed lessons, and quiz attempts.
class ProgressRepository {
  final JsonStorageService storage;

  ProgressRepository({required this.storage});

  Future<LearningProgressModel> getProgress() async {
    final data = await storage.readJson(AppConfig.fileProgress);
    return LearningProgressModel.fromJson(data);
  }

  /// Records a completed lesson topic without duplicating.
  Future<bool> markLessonCompleted(String topicId) async {
    final progress = await getProgress();
    if (progress.completedLessons.contains(topicId)) {
      return false; // Already recorded
    }

    final updatedLessons = List<String>.from(progress.completedLessons)..add(topicId);
    final updated = LearningProgressModel(
      completedLessons: updatedLessons,
      masteredTopics: progress.masteredTopics,
      totalQuizzesTaken: progress.totalQuizzesTaken,
      totalCorrectAnswers: progress.totalCorrectAnswers,
      totalQuestionsAttempted: progress.totalQuestionsAttempted,
      topicScores: progress.topicScores,
    );

    await storage.writeJson(AppConfig.fileProgress, updated.toJson());
    return true;
  }

  /// Records a quiz attempt and updates overall accuracy and scores.
  Future<void> recordQuizAttempt(QuizAttemptModel attempt) async {
    final data = await storage.readJson(AppConfig.fileProgress);
    final attempts = (data['quiz_attempts'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    attempts.insert(0, attempt.toJson()); // Most recent first

    final int totalQuizzes = (data['total_quizzes_taken'] as int? ?? 0) + 1;
    final int totalCorrect = (data['total_correct_answers'] as int? ?? 0) + attempt.correctCount;
    final int totalAttempted = (data['total_questions_attempted'] as int? ?? 0) + attempt.totalQuestions;

    final topicScores = Map<String, dynamic>.from(data['topic_scores'] as Map? ?? {});
    final currentBest = (topicScores[attempt.topicId] as num?)?.toInt() ?? 0;
    if (attempt.percentage.toInt() > currentBest) {
      topicScores[attempt.topicId] = attempt.percentage.toInt();
    }

    final masteredTopics = List<String>.from(data['mastered_topics'] as List? ?? []);
    if (attempt.percentage >= 80.0 && !masteredTopics.contains(attempt.topicId)) {
      masteredTopics.add(attempt.topicId);
    }

    data['quiz_attempts'] = attempts;
    data['total_quizzes_taken'] = totalQuizzes;
    data['total_correct_answers'] = totalCorrect;
    data['total_questions_attempted'] = totalAttempted;
    data['topic_scores'] = topicScores;
    data['mastered_topics'] = masteredTopics;

    await storage.writeJson(AppConfig.fileProgress, data);
  }

  /// Retrieves list of past quiz attempts.
  Future<List<QuizAttemptModel>> getQuizAttempts() async {
    final data = await storage.readJson(AppConfig.fileProgress);
    final attempts = data['quiz_attempts'] as List<dynamic>? ?? [];
    return attempts
        .map((e) => QuizAttemptModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

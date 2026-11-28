/// Model representing a reward transaction in rewards.json.
class RewardTransactionModel {
  final String id;
  final String timestamp;
  final int points;
  final String reason;
  final String sourceId;
  final int balanceAfter;

  const RewardTransactionModel({
    required this.id,
    required this.timestamp,
    required this.points,
    required this.reason,
    required this.sourceId,
    required this.balanceAfter,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp,
        'points': points,
        'reason': reason,
        'source_id': sourceId,
        'balance_after': balanceAfter,
      };

  factory RewardTransactionModel.fromJson(Map<String, dynamic> json) =>
      RewardTransactionModel(
        id: json['id'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        points: json['points'] as int? ?? 0,
        reason: json['reason'] as String? ?? '',
        sourceId: json['source_id'] as String? ?? '',
        balanceAfter: json['balance_after'] as int? ?? 0,
      );
}

/// Consolidated learning progress data from progress.json.
class LearningProgressModel {
  final List<String> completedLessons;
  final List<String> masteredTopics;
  final int totalQuizzesTaken;
  final int totalCorrectAnswers;
  final int totalQuestionsAttempted;
  final Map<String, int> topicScores;

  const LearningProgressModel({
    required this.completedLessons,
    required this.masteredTopics,
    required this.totalQuizzesTaken,
    required this.totalCorrectAnswers,
    required this.totalQuestionsAttempted,
    required this.topicScores,
  });

  double get overallAccuracy => totalQuestionsAttempted == 0
      ? 0.0
      : (totalCorrectAnswers / totalQuestionsAttempted * 100);

  Map<String, dynamic> toJson() => {
        'completed_lessons': completedLessons,
        'mastered_topics': masteredTopics,
        'total_quizzes_taken': totalQuizzesTaken,
        'total_correct_answers': totalCorrectAnswers,
        'total_questions_attempted': totalQuestionsAttempted,
        'topic_scores': topicScores,
      };

  factory LearningProgressModel.fromJson(Map<String, dynamic> json) {
    final scoresRaw = json['topic_scores'] as Map<String, dynamic>? ?? {};
    final scores = scoresRaw.map((k, v) => MapEntry(k, (v as num).toInt()));

    return LearningProgressModel(
      completedLessons: (json['completed_lessons'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      masteredTopics: (json['mastered_topics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      totalQuizzesTaken: json['total_quizzes_taken'] as int? ?? 0,
      totalCorrectAnswers: json['total_correct_answers'] as int? ?? 0,
      totalQuestionsAttempted: json['total_questions_attempted'] as int? ?? 0,
      topicScores: scores,
    );
  }
}

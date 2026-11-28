/// Question types supported in EasyLearning.
enum QuizQuestionType {
  mcq,
  fillInBlank,
  chooseVerb,
  identifyTense,
  sentenceCorrection,
  sentenceTransformation;

  static QuizQuestionType fromString(String type) {
    switch (type) {
      case 'fill_in_blank':
        return QuizQuestionType.fillInBlank;
      case 'choose_verb':
        return QuizQuestionType.chooseVerb;
      case 'identify_tense':
        return QuizQuestionType.identifyTense;
      case 'sentence_correction':
        return QuizQuestionType.sentenceCorrection;
      case 'sentence_transformation':
        return QuizQuestionType.sentenceTransformation;
      case 'mcq':
      default:
        return QuizQuestionType.mcq;
    }
  }

  String toFormattedString() {
    switch (this) {
      case QuizQuestionType.mcq:
        return 'Multiple Choice';
      case QuizQuestionType.fillInBlank:
        return 'Fill in the Blank';
      case QuizQuestionType.chooseVerb:
        return 'Choose the Verb';
      case QuizQuestionType.identifyTense:
        return 'Identify Tense';
      case QuizQuestionType.sentenceCorrection:
        return 'Sentence Correction';
      case QuizQuestionType.sentenceTransformation:
        return 'Transformation';
    }
  }
}

class QuizQuestionModel {
  final String id;
  final QuizQuestionType type;
  final String topicId;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  const QuizQuestionModel({
    required this.id,
    required this.type,
    required this.topicId,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'topic_id': topicId,
        'question': question,
        'options': options,
        'correct_answer': correctAnswer,
        'explanation': explanation,
      };

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) =>
      QuizQuestionModel(
        id: json['id'] as String? ?? '',
        type: QuizQuestionType.fromString(json['type'] as String? ?? 'mcq'),
        topicId: json['topic_id'] as String? ?? '',
        question: json['question'] as String? ?? '',
        options: (json['options'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        correctAnswer: json['correct_answer'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
      );
}

class QuizAttemptModel {
  final String id;
  final String topicId;
  final String timestamp;
  final int totalQuestions;
  final int correctCount;
  final double percentage;
  final int earnedPoints;
  final List<QuestionReviewItem> reviews;

  const QuizAttemptModel({
    required this.id,
    required this.topicId,
    required this.timestamp,
    required this.totalQuestions,
    required this.correctCount,
    required this.percentage,
    required this.earnedPoints,
    required this.reviews,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic_id': topicId,
        'timestamp': timestamp,
        'total_questions': totalQuestions,
        'correct_count': correctCount,
        'percentage': percentage,
        'earned_points': earnedPoints,
        'reviews': reviews.map((r) => r.toJson()).toList(),
      };

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) =>
      QuizAttemptModel(
        id: json['id'] as String? ?? '',
        topicId: json['topic_id'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        totalQuestions: json['total_questions'] as int? ?? 0,
        correctCount: json['correct_count'] as int? ?? 0,
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
        earnedPoints: json['earned_points'] as int? ?? 0,
        reviews: (json['reviews'] as List<dynamic>?)
                ?.map((r) =>
                    QuestionReviewItem.fromJson(r as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class QuestionReviewItem {
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final String explanation;

  const QuestionReviewItem({
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'user_answer': userAnswer,
        'correct_answer': correctAnswer,
        'is_correct': isCorrect,
        'explanation': explanation,
      };

  factory QuestionReviewItem.fromJson(Map<String, dynamic> json) =>
      QuestionReviewItem(
        question: json['question'] as String? ?? '',
        userAnswer: json['user_answer'] as String? ?? '',
        correctAnswer: json['correct_answer'] as String? ?? '',
        isCorrect: json['is_correct'] as bool? ?? false,
        explanation: json['explanation'] as String? ?? '',
      );
}

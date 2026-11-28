import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/quiz_model.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/quiz_repository.dart';
import 'task_provider.dart';
import 'user_provider.dart';

/// Provider managing active quiz flow, scoring, review generation, and reward awarding.
class QuizProvider extends ChangeNotifier {
  final QuizRepository quizRepository;
  final ProgressRepository progressRepository;
  final Uuid uuid;

  List<QuizQuestionModel> _activeQuestions = [];
  List<QuizQuestionModel> get activeQuestions => _activeQuestions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  String? _selectedAnswer;
  String? get selectedAnswer => _selectedAnswer;

  bool _isAnswerSubmitted = false;
  bool get isAnswerSubmitted => _isAnswerSubmitted;

  final List<QuestionReviewItem> _reviews = [];
  List<QuestionReviewItem> get reviews => _reviews;

  QuizAttemptModel? _lastResult;
  QuizAttemptModel? get lastResult => _lastResult;

  bool _isQuizCompleted = false;
  bool get isQuizCompleted => _isQuizCompleted;

  String _currentTopicId = 'all';
  String get currentTopicId => _currentTopicId;

  QuizProvider({
    required this.quizRepository,
    required this.progressRepository,
    Uuid? uuid,
  }) : uuid = uuid ?? const Uuid();

  QuizQuestionModel? get currentQuestion {
    if (_activeQuestions.isEmpty || _currentIndex >= _activeQuestions.length) {
      return null;
    }
    return _activeQuestions[_currentIndex];
  }

  double get progressRatio =>
      _activeQuestions.isEmpty ? 0.0 : (_currentIndex / _activeQuestions.length);

  /// Initializes and starts a new quiz for a given topic or all topics.
  Future<void> startQuiz({
    String topicId = 'all',
    int questionLimit = 5,
  }) async {
    _currentTopicId = topicId;
    _currentIndex = 0;
    _selectedAnswer = null;
    _isAnswerSubmitted = false;
    _isQuizCompleted = false;
    _reviews.clear();
    _lastResult = null;

    final all = topicId == 'all'
        ? await quizRepository.getAllQuestions()
        : await quizRepository.getQuestionsByTopic(topicId);

    final pool = List<QuizQuestionModel>.from(all)..shuffle();
    _activeQuestions = pool.take(questionLimit).toList();

    notifyListeners();
  }

  void selectAnswer(String answer) {
    if (_isAnswerSubmitted) return;
    _selectedAnswer = answer;
    notifyListeners();
  }

  /// Evaluates current answer, shows instant feedback.
  void submitCurrentAnswer() {
    final q = currentQuestion;
    if (q == null || _selectedAnswer == null || _isAnswerSubmitted) return;

    _isAnswerSubmitted = true;
    final isCorrect = _selectedAnswer!.trim().toLowerCase() ==
        q.correctAnswer.trim().toLowerCase();

    _reviews.add(QuestionReviewItem(
      question: q.question,
      userAnswer: _selectedAnswer!,
      correctAnswer: q.correctAnswer,
      isCorrect: isCorrect,
      explanation: q.explanation,
    ));

    notifyListeners();
  }

  /// Advances to the next question or completes the quiz.
  Future<void> nextQuestion({
    required UserProvider userProvider,
    required TaskProvider taskProvider,
  }) async {
    if (_currentIndex < _activeQuestions.length - 1) {
      _currentIndex += 1;
      _selectedAnswer = null;
      _isAnswerSubmitted = false;
      notifyListeners();
    } else {
      await _finishQuiz(userProvider: userProvider, taskProvider: taskProvider);
    }
  }

  Future<void> _finishQuiz({
    required UserProvider userProvider,
    required TaskProvider taskProvider,
  }) async {
    final correctCount = _reviews.where((r) => r.isCorrect).length;
    final total = _reviews.length;
    final percentage = total == 0 ? 0.0 : (correctCount / total * 100);
    final earnedPoints = correctCount * AppConstants.pointsCorrectQuizAnswer;

    final attemptId = uuid.v4();
    final attempt = QuizAttemptModel(
      id: attemptId,
      topicId: _currentTopicId,
      timestamp: DateTime.now().toUtc().toIso8601String(),
      totalQuestions: total,
      correctCount: correctCount,
      percentage: percentage,
      earnedPoints: earnedPoints,
      reviews: List.from(_reviews),
    );

    _lastResult = attempt;
    _isQuizCompleted = true;

    // Record in local progress
    await progressRepository.recordQuizAttempt(attempt);

    // Award points locally if earned
    if (earnedPoints > 0) {
      await userProvider.awardPoints(
        points: earnedPoints,
        reason: 'Quiz completion: $correctCount/$total correct',
        sourceId: 'quiz_attempt_$attemptId',
      );
    }

    // Update daily tasks progress
    if (_currentTopicId.contains('tense') || _currentTopicId == 'all') {
      await taskProvider.incrementTaskProgress('quiz_tenses', amount: correctCount);
    }
    if (_currentTopicId == 'verbs') {
      await taskProvider.incrementTaskProgress('quiz_verbs', amount: correctCount);
    }

    // Check achievement for 100% quiz
    if (percentage >= 100.0) {
      await taskProvider.updateAchievement('badge_quiz_champion', 1);
    }

    notifyListeners();
  }

  void retryQuiz() {
    startQuiz(topicId: _currentTopicId, questionLimit: _activeQuestions.length);
  }
}

import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/quiz_model.dart';
import '../widgets/custom_button.dart';
import 'quiz_screen.dart';

/// Comprehensive scorecard and review screen after finishing a quiz.
class ResultsScreen extends StatelessWidget {
  final QuizAttemptModel attempt;

  const ResultsScreen({super.key, required this.attempt});

  @override
  Widget build(BuildContext context) {
    final percentage = attempt.percentage.toInt();
    final isPassed = percentage >= 60;
    final isMastered = percentage >= 80;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              // Scorecard Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: isMastered
                      ? AppConstants.greenGradient
                      : isPassed
                          ? AppConstants.heroGradient
                          : AppConstants.coralGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: (isPassed
                              ? AppConstants.primaryBlue
                              : AppConstants.berryRed)
                          .withAlpha(70),
                      offset: const Offset(0, 8),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Percentage Circle
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(25),
                            offset: const Offset(0, 4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$percentage%',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isPassed
                                  ? const Color(0xFF1B5E20)
                                  : AppConstants.berryRed,
                            ),
                          ),
                          Text(
                            'Accuracy',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      isMastered
                          ? 'Outstanding Work!'
                          : isPassed
                              ? 'Good Effort!'
                              : 'Keep Practicing!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You answered ${attempt.correctCount} out of ${attempt.totalQuestions} questions correctly!',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Earned Points Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(50),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on_rounded,
                              color: AppConstants.sunnyYellow, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '+${attempt.earnedPoints} Points Earned',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Questions Review Section Header
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Question Review',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Review List
              ...attempt.reviews.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final r = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: r.isCorrect
                          ? AppConstants.grassGreen.withAlpha(60)
                          : AppConstants.berryRed.withAlpha(60),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            r.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: r.isCorrect
                                ? AppConstants.grassGreen
                                : AppConstants.berryRed,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Q$idx: ${r.question}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your Answer: ${r.userAnswer}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: r.isCorrect
                              ? const Color(0xFF1B5E20)
                              : AppConstants.berryRed,
                        ),
                      ),
                      if (!r.isCorrect) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Correct Answer: ${r.correctAnswer}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.grassGreen,
                          ),
                        ),
                      ],
                      if (r.explanation.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          r.explanation,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppConstants.textMuted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),

              // Action Buttons: Try Again & Return Home
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(topicId: attempt.topicId),
                          ),
                        );
                      },
                      child: const Text('Try Again'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Done',
                      icon: Icons.home_rounded,
                      gradient: AppConstants.heroGradient,
                      height: 50,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

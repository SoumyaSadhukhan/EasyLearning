import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/quiz_model.dart';
import '../../logic/providers/quiz_provider.dart';
import '../../logic/providers/task_provider.dart';
import '../../logic/providers/user_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/progress_bar.dart';
import 'results_screen.dart';

/// Interactive quiz screen running questions across 6 formats with instant feedback.
class QuizScreen extends StatefulWidget {
  final String topicId;

  const QuizScreen({super.key, this.topicId = 'all'});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().startQuiz(
            topicId: widget.topicId,
            questionLimit: 10,
          );
    });
  }

  Color _getTypeColor(QuizQuestionType type) {
    switch (type) {
      case QuizQuestionType.mcq:
        return AppConstants.primaryBlue;
      case QuizQuestionType.fillInBlank:
        return AppConstants.accentPurple;
      case QuizQuestionType.chooseVerb:
        return AppConstants.grassGreen;
      case QuizQuestionType.identifyTense:
        return AppConstants.playfulOrange;
      case QuizQuestionType.sentenceCorrection:
        return AppConstants.berryRed;
      case QuizQuestionType.sentenceTransformation:
        return const Color(0xFF009688);
    }
  }

  Future<void> _handleNext() async {
    final quizProvider = context.read<QuizProvider>();
    final userProvider = context.read<UserProvider>();
    final taskProvider = context.read<TaskProvider>();

    final isLast = quizProvider.currentIndex == quizProvider.activeQuestions.length - 1;

    await quizProvider.nextQuestion(
      userProvider: userProvider,
      taskProvider: taskProvider,
    );

    if (isLast && mounted) {
      final attempt = quizProvider.lastResult;
      if (attempt != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultsScreen(attempt: attempt),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    final currentQ = quizProvider.currentQuestion;
    final totalQ = quizProvider.activeQuestions.length;
    final currentIdx = quizProvider.currentIndex;
    final isSubmitted = quizProvider.isAnswerSubmitted;
    final selectedAnswer = quizProvider.selectedAnswer;

    if (quizProvider.activeQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Grammar Quiz')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final typeColor = currentQ != null
        ? _getTypeColor(currentQ.type)
        : AppConstants.primaryBlue;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Quiz'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConstants.sunnyYellow.withAlpha(80)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.monetization_on_rounded,
                        color: AppConstants.sunnyYellow, size: 16),
                    SizedBox(width: 4),
                    Text(
                      '+5 pts',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD38B00),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress Bar & Counter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${currentIdx + 1} of $totalQ',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textDark,
                    ),
                  ),
                  Text(
                    '${(quizProvider.progressRatio * 100).toInt()}% Done',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppProgressBar(
                value: (currentIdx + 1) / totalQ,
                height: 10,
                gradient: AppConstants.heroGradient,
              ),
              const SizedBox(height: 20),

              // Question Card
              if (currentQ != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.black.withAlpha(15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Type Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: typeColor.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          currentQ.type.toFormattedString().toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: typeColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Question Prompt Text
                      Text(
                        currentQ.question,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textDark,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Options List
                      ...currentQ.options.map((option) {
                        final isSelected = selectedAnswer == option;
                        final isCorrect =
                            option.trim().toLowerCase() == currentQ.correctAnswer.trim().toLowerCase();

                        Color optionBg = Colors.white;
                        Color optionBorder = const Color(0xFFE2E8F0);
                        Color optionTextColor = AppConstants.textDark;

                        if (isSubmitted) {
                          if (isCorrect) {
                            optionBg = const Color(0xFFE8F8F0);
                            optionBorder = AppConstants.grassGreen;
                            optionTextColor = const Color(0xFF1B5E20);
                          } else if (isSelected && !isCorrect) {
                            optionBg = const Color(0xFFFFEBEE);
                            optionBorder = AppConstants.berryRed;
                            optionTextColor = AppConstants.berryRed;
                          }
                        } else if (isSelected) {
                          optionBg = const Color(0xFFEBF5FB);
                          optionBorder = AppConstants.primaryBlue;
                          optionTextColor = AppConstants.primaryBlue;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: isSubmitted
                                ? null
                                : () => quizProvider.selectAnswer(option),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: optionBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: optionBorder,
                                  width: isSelected || (isSubmitted && isCorrect)
                                      ? 2.0
                                      : 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? AppConstants.primaryBlue
                                            : Colors.grey.shade400,
                                        width: 2,
                                      ),
                                      color: isSelected
                                          ? AppConstants.primaryBlue
                                          : Colors.transparent,
                                    ),
                                    child: isSelected
                                        ? const Icon(Icons.check,
                                            size: 14, color: Colors.white)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      option,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: optionTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Instant Feedback Card when submitted
                if (isSubmitted) ...[
                  Builder(builder: (context) {
                    final isCorrect = selectedAnswer?.trim().toLowerCase() ==
                        currentQ.correctAnswer.trim().toLowerCase();

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? const Color(0xFFE8F8F0)
                            : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isCorrect
                              ? AppConstants.grassGreen.withAlpha(90)
                              : AppConstants.playfulOrange.withAlpha(90),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: isCorrect
                                    ? AppConstants.grassGreen
                                    : AppConstants.berryRed,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isCorrect ? 'Great Job! (+5 pts)' : 'Not Quite!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isCorrect
                                      ? const Color(0xFF1B5E20)
                                      : AppConstants.berryRed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currentQ.explanation,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppConstants.textDark,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],

                // Action Button (Submit or Next)
                if (!isSubmitted)
                  CustomButton(
                    text: 'Submit Answer',
                    icon: Icons.check_rounded,
                    gradient: AppConstants.heroGradient,
                    onPressed: selectedAnswer == null
                        ? null
                        : () => quizProvider.submitCurrentAnswer(),
                    width: double.infinity,
                  )
                else
                  CustomButton(
                    text: currentIdx < totalQ - 1
                        ? 'Next Question'
                        : 'View Scorecard',
                    icon: Icons.arrow_forward_rounded,
                    gradient: AppConstants.greenGradient,
                    onPressed: _handleNext,
                    width: double.infinity,
                  ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

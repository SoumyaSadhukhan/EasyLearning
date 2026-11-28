import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/grammar_model.dart';
import '../../logic/providers/grammar_provider.dart';
import '../../logic/providers/task_provider.dart';
import '../../logic/providers/user_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/reward_dialog.dart';

/// Detailed view of a grammar topic with rules, examples, kid tips, and completion reward.
class LessonScreen extends StatefulWidget {
  final GrammarTopicModel topic;

  const LessonScreen({super.key, required this.topic});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isClaiming = false;

  Color _parseColor(String hex) {
    try {
      final buffer = StringBuffer();
      if (hex.length == 7) buffer.write('ff');
      buffer.write(hex.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return AppConstants.primaryBlue;
    }
  }

  Future<void> _handleCompleteLesson() async {
    final grammarProvider = context.read<GrammarProvider>();
    final userProvider = context.read<UserProvider>();
    final taskProvider = context.read<TaskProvider>();

    setState(() => _isClaiming = true);

    try {
      final isNew = await grammarProvider.completeLesson(widget.topic.id);
      if (isNew) {
        // Award points
        await userProvider.awardPoints(
          points: AppConstants.pointsLessonCompletion,
          reason: 'Completed ${widget.topic.title} lesson',
          sourceId: 'lesson_${widget.topic.id}',
        );
        // Advance daily quest
        await taskProvider.incrementTaskProgress('lesson_read');

        if (mounted) {
          await RewardDialog.show(
            context,
            pointsEarned: AppConstants.pointsLessonCompletion,
            title: 'Lesson Completed!',
            message:
                'You mastered "${widget.topic.title}" and earned ${AppConstants.pointsLessonCompletion} points!',
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lesson already marked completed!'),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isClaiming = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final grammarProvider = context.watch<GrammarProvider>();
    final isCompleted =
        grammarProvider.completedLessonIds.contains(widget.topic.id);
    final themeColor = _parseColor(widget.topic.color);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic.title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kid Tip Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppConstants.sunnyYellow.withAlpha(90), width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_rounded,
                      color: AppConstants.sunnyYellow,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Super Kid Tip',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD38B00),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.topic.kidTip,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF7A5200),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Theory Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withAlpha(15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_stories_rounded,
                            color: themeColor, size: 22),
                        const SizedBox(width: 8),
                        const Text(
                          'What is it?',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.topic.theory,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Important Rules Section
              if (widget.topic.rules.isNotEmpty) ...[
                const Text(
                  'Rules to Remember',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                ...widget.topic.rules.map(
                  (rule) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: themeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            rule,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppConstants.textDark,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Examples Section
              if (widget.topic.examples.isNotEmpty) ...[
                const Text(
                  'Sentence Examples',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                ...widget.topic.examples.map(
                  (ex) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black.withAlpha(15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: themeColor.withAlpha(25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                ex.highlight,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: themeColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ex.sentence,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppConstants.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Complete Lesson Button
              CustomButton(
                text: isCompleted ? 'Lesson Mastered!' : 'Complete Lesson (+10 pts)',
                icon: isCompleted ? Icons.check_circle_rounded : Icons.star_rounded,
                gradient: isCompleted
                    ? AppConstants.greenGradient
                    : AppConstants.heroGradient,
                isLoading: _isClaiming,
                onPressed: isCompleted ? null : _handleCompleteLesson,
                width: double.infinity,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

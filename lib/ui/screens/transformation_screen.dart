import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/sentence_model.dart';
import '../../logic/providers/task_provider.dart';
import '../../logic/providers/transformation_provider.dart';
import '../../logic/providers/user_provider.dart';
import '../../logic/services/pronunciation_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/reward_dialog.dart';

/// Interactive Sentence Transformation Engine screen featuring:
/// - Rich sentence dataset with categories and custom sentence storage
/// - 2-Step Tense Selection (Time Period: Present / Past / Future + Aspect: Simple / Continuous / Perfect / Perfect Continuous)
/// - Instant visual diff highlighting and kid-friendly grammar explanations
/// - Practice challenge and answer evaluation
class TransformationScreen extends StatefulWidget {
  final String? initialTenseName;

  const TransformationScreen({super.key, this.initialTenseName});

  @override
  State<TransformationScreen> createState() => _TransformationScreenState();
}

class _TransformationScreenState extends State<TransformationScreen> {
  final _inputController = TextEditingController();
  final _childAnswerController = TextEditingController();
  late final PronunciationService _pronunciationService;

  static const List<String> _periods = ['Present', 'Past', 'Future'];
  static const List<String> _aspects = [
    'Simple',
    'Continuous',
    'Perfect',
    'Perfect Continuous',
  ];

  @override
  void initState() {
    super.initState();
    _pronunciationService = PronunciationService.instance;
    _pronunciationService.initialize();
    _pronunciationService.onStateChanged = () {
      if (mounted) setState(() {});
    };

    final provider = context.read<TransformationProvider>();
    _inputController.text = provider.inputSentence;

    if (widget.initialTenseName != null) {
      final name = widget.initialTenseName!.toLowerCase();
      String matchedId = 'present_continuous';

      if (name.contains('present') && name.contains('continuous')) {
        matchedId = 'present_continuous';
      } else if (name.contains('present') && name.contains('perfect') && name.contains('cont')) {
        matchedId = 'present_perfect_continuous';
      } else if (name.contains('present') && name.contains('perfect')) {
        matchedId = 'present_perfect';
      } else if (name.contains('present')) {
        matchedId = 'simple_present';
      } else if (name.contains('past') && name.contains('continuous')) {
        matchedId = 'past_continuous';
      } else if (name.contains('past') && name.contains('perfect') && name.contains('cont')) {
        matchedId = 'past_perfect_continuous';
      } else if (name.contains('past') && name.contains('perfect')) {
        matchedId = 'past_perfect';
      } else if (name.contains('past')) {
        matchedId = 'simple_past';
      } else if (name.contains('future') && name.contains('continuous')) {
        matchedId = 'future_continuous';
      } else if (name.contains('future') && name.contains('perfect') && name.contains('cont')) {
        matchedId = 'future_perfect_continuous';
      } else if (name.contains('future') && name.contains('perfect')) {
        matchedId = 'future_perfect';
      } else if (name.contains('future')) {
        matchedId = 'simple_future';
      }

      provider.setTargetTense(matchedId);
    }
  }

  @override
  void dispose() {
    _pronunciationService.onStateChanged = null;
    _pronunciationService.stop();
    _inputController.dispose();
    _childAnswerController.dispose();
    super.dispose();
  }

  bool _isSpeakingText(String text) {
    return _pronunciationService.isSpeaking &&
        _pronunciationService.currentlySpeakingText == text.trim();
  }

  void _togglePronounce(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (_isSpeakingText(clean)) {
      _pronunciationService.stop();
    } else {
      _pronunciationService.speak(clean);
    }
  }

  Future<void> _handleCheckAnswer() async {
    final provider = context.read<TransformationProvider>();
    final userProvider = context.read<UserProvider>();
    final taskProvider = context.read<TaskProvider>();

    final answer = _childAnswerController.text.trim();
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type your transformed sentence!')),
      );
      return;
    }

    final eval = provider.checkAnswer(answer);

    if (eval.isCorrect) {
      await userProvider.awardPoints(
        points: AppConstants.pointsCorrectQuizAnswer,
        reason: 'Transformed sentence to ${provider.currentResult?.targetTenseName}',
        sourceId: 'trans_${DateTime.now().millisecondsSinceEpoch}',
      );
      await taskProvider.incrementTaskProgress('transformation');

      if (mounted) {
        await RewardDialog.show(
          context,
          pointsEarned: AppConstants.pointsCorrectQuizAnswer,
          title: 'Magic Master!',
          message: 'Your sentence transformation is spot-on!',
        );
      }
    }
  }

  void _showSentencePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _SentencePickerModal(
          onSelect: (sentence) {
            setState(() {
              _inputController.text = sentence.sentence;
              _childAnswerController.clear();
            });
            context.read<TransformationProvider>().selectSentence(sentence);
            Navigator.pop(ctx);
          },
        );
      },
    );
  }

  Future<void> _handleSaveCustomSentence() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final provider = context.read<TransformationProvider>();
    await provider.saveCustomSentence(text);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved sentence to "My Sentences"!'),
          backgroundColor: AppConstants.grassGreen,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformationProvider>();
    final result = provider.currentResult;
    final eval = provider.evaluationResult;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Magic Transformer'),
        actions: [
          IconButton(
            tooltip: 'Browse Sentences',
            icon: const Icon(Icons.collections_bookmark_rounded),
            onPressed: () => _showSentencePickerBottomSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Hero Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppConstants.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_fix_high_rounded,
                        color: Colors.white, size: 36),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sentence Magic Lab',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Pick any sentence, choose Time & Aspect, and transform grammar like magic!',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Step 1: Sentence Selection & Changing
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '1. Choose or Change Sentence',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textDark,
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text('Browse 80+'),
                    onPressed: () => _showSentencePickerBottomSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Category Quick Chips
              if (provider.categories.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: provider.categories.map((cat) {
                      final isSelected = provider.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppConstants.primaryBlue.withAlpha(45),
                          checkmarkColor: AppConstants.primaryBlue,
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppConstants.primaryBlue : AppConstants.textDark,
                          ),
                          onSelected: (_) {
                            provider.setCategory(cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Sentence Input / Editor Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black.withAlpha(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            decoration: InputDecoration(
                              labelText: 'Starting Sentence',
                              hintText: 'e.g., The cat climbs the tall tree.',
                              border: InputBorder.none,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.refresh_rounded, color: AppConstants.primaryBlue),
                                tooltip: 'Apply Sentence',
                                onPressed: () {
                                  provider.setInputSentence(_inputController.text);
                                },
                              ),
                            ),
                            onSubmitted: (val) => provider.setInputSentence(val),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Pronounce starting sentence (Indian English)',
                          icon: Icon(
                            _isSpeakingText(_inputController.text)
                                ? Icons.volume_up_rounded
                                : Icons.volume_up_outlined,
                            color: _isSpeakingText(_inputController.text)
                                ? AppConstants.grassGreen
                                : AppConstants.primaryBlue,
                            size: 26,
                          ),
                          onPressed: () {
                            _togglePronounce(_inputController.text);
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _handleSaveCustomSentence,
                          icon: const Icon(Icons.bookmark_add_rounded, size: 16),
                          label: const Text('Save to My Sentences', style: TextStyle(fontSize: 12)),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Transform', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            provider.setInputSentence(_inputController.text);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Step 2: Two-Step Tense Selection
              const Text(
                '2. Choose Time & Aspect',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 10),

              // Period Selector (Present / Past / Future)
              const Text(
                'A. Time Period:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: _periods.map((period) {
                  final isSelected = provider.selectedPeriod == period;
                  final (icon, color) = switch (period) {
                    'Present' => (Icons.wb_sunny_rounded, AppConstants.playfulOrange),
                    'Past' => (Icons.history_rounded, AppConstants.accentPurple),
                    'Future' => (Icons.rocket_launch_rounded, AppConstants.primaryBlue),
                    _ => (Icons.schedule_rounded, AppConstants.primaryBlue),
                  };

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _childAnswerController.clear();
                          });
                          provider.setPeriod(period);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? color.withAlpha(35) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? color : Colors.black.withAlpha(20),
                              width: isSelected ? 2.0 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 20, color: isSelected ? color : AppConstants.textMuted),
                              const SizedBox(height: 4),
                              Text(
                                period,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? color : AppConstants.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Aspect Selector (Simple / Continuous / Perfect / Perfect Continuous)
              const Text(
                'B. Tense Aspect:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _aspects.map((aspect) {
                  final isSelected = provider.selectedAspect == aspect;
                  final icon = switch (aspect) {
                    'Simple' => Icons.adjust_rounded,
                    'Continuous' => Icons.waves_rounded,
                    'Perfect' => Icons.check_circle_outline_rounded,
                    'Perfect Continuous' => Icons.all_inclusive_rounded,
                    _ => Icons.circle_outlined,
                  };

                  return FilterChip(
                    avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : AppConstants.textMuted),
                    label: Text(aspect),
                    selected: isSelected,
                    selectedColor: AppConstants.accentPurple,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppConstants.textDark,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _childAnswerController.clear();
                      });
                      provider.setAspect(aspect);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // Combined Target Tense Indicator Pill
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppConstants.primaryBlue.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConstants.primaryBlue.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppConstants.primaryBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Target Tense: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppConstants.primaryBlue.withAlpha(200),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        result?.targetTenseName ?? '${provider.selectedPeriod} ${provider.selectedAspect}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Practice Challenge Section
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
                    const Row(
                      children: [
                        Icon(Icons.edit_note_rounded,
                            color: AppConstants.primaryBlue, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Your Turn to Try!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Transform "${provider.inputSentence}" into ${result?.targetTenseName ?? "Target Tense"}:',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _childAnswerController,
                      decoration: const InputDecoration(
                        hintText: 'Type your transformed sentence here...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    CustomButton(
                      text: 'Check My Answer',
                      icon: Icons.spellcheck_rounded,
                      gradient: AppConstants.coralGradient,
                      onPressed: _handleCheckAnswer,
                      height: 48,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Evaluation Feedback Banner
              if (eval != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: eval.isCorrect
                        ? const Color(0xFFE8F8F0)
                        : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: eval.isCorrect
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
                            eval.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.lightbulb_outline_rounded,
                            color: eval.isCorrect
                                ? AppConstants.grassGreen
                                : AppConstants.playfulOrange,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            eval.isCorrect ? 'Correct!' : 'Almost There!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: eval.isCorrect
                                  ? const Color(0xFF1B5E20)
                                  : const Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        eval.feedback,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Expected: ${eval.expectedSentence}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppConstants.primaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Magic Transformation Result & Highlighted Tokens
              if (result != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppConstants.primaryBlue.withAlpha(50),
                        width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded,
                              color: AppConstants.sunnyYellow, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Magic Formula (${result.targetTenseName})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textDark,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Pronounce transformed sentence (Indian English)',
                            icon: Icon(
                              _isSpeakingText(result.transformedSentence)
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_up_outlined,
                              color: _isSpeakingText(result.transformedSentence)
                                  ? AppConstants.grassGreen
                                  : AppConstants.primaryBlue,
                              size: 26,
                            ),
                            onPressed: () {
                              _togglePronounce(result.transformedSentence);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Highlighted Difference Chips
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: result.highlightedTokens.map((span) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: span.isChanged
                                  ? AppConstants.grassGreen.withAlpha(30)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: span.isChanged
                                    ? AppConstants.grassGreen
                                    : Colors.black.withAlpha(20),
                                width: span.isChanged ? 1.5 : 1.0,
                              ),
                            ),
                            child: Text(
                              span.text,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: span.isChanged
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: span.isChanged
                                    ? const Color(0xFF1B5E20)
                                    : AppConstants.textDark,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Kid-Friendly Explanation
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 18, color: AppConstants.primaryBlue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                result.explanation,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppConstants.textDark,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet allowing searching, category filtering, and selecting from 80+ sentences.
class _SentencePickerModal extends StatefulWidget {
  final ValueChanged<TransformationSentenceModel> onSelect;

  const _SentencePickerModal({required this.onSelect});

  @override
  State<_SentencePickerModal> createState() => _SentencePickerModalState();
}

class _SentencePickerModalState extends State<_SentencePickerModal> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformationProvider>();
    final allSentences = provider.sentences;

    final filtered = allSentences.where((s) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.sentence.toLowerCase().contains(q) ||
          s.verb.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              // Title Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Choose a Sentence',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDark,
                      ),
                    ),
                    Text(
                      '${filtered.length} available',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search sentences, verbs, or categories...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    setState(() => _searchQuery = val.trim());
                  },
                ),
              ),

              // Category Pills in Modal
              if (provider.categories.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.categories.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 6),
                      itemBuilder: (context, idx) {
                        final cat = provider.categories[idx];
                        final isSelected = provider.selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppConstants.primaryBlue.withAlpha(40),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppConstants.primaryBlue : AppConstants.textDark,
                          ),
                          onSelected: (_) {
                            provider.setCategory(cat);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],

              const Divider(height: 12),

              // Sentences List
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No sentences found.',
                          style: TextStyle(color: AppConstants.textMuted),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final item = filtered[idx];
                          final isCurrent = item.sentence == provider.inputSentence;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              onTap: () => widget.onSelect(item),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? AppConstants.primaryBlue.withAlpha(15)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isCurrent
                                        ? AppConstants.primaryBlue
                                        : Colors.black.withAlpha(15),
                                    width: isCurrent ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppConstants.primaryBlue.withAlpha(25),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item.category,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppConstants.primaryBlue,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppConstants.grassGreen.withAlpha(25),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Verb: ${item.verb}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppConstants.grassGreen,
                                            ),
                                          ),
                                        ),
                                        if (item.isCustom) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppConstants.playfulOrange.withAlpha(25),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Custom',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppConstants.playfulOrange,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        if (item.isCustom)
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded,
                                                size: 18, color: Colors.redAccent),
                                            onPressed: () {
                                              provider.deleteCustomSentence(item.id);
                                            },
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.sentence,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                        color: AppConstants.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../logic/providers/tense_learning_provider.dart';
import '../../logic/services/pronunciation_service.dart';

/// Child-friendly Tense Practice Screen tailored for a 6-7 year old girl:
/// - Upper "Last Sentence" history box (moves up after clicking Change) + Indian English female sound
/// - Active sentence box (starts in Simple Present) with ALWAYS-highlighted verb + Indian English female sound
/// - Direct custom sentence input field so user can type any new line to convert and pronounce
/// - Two simple dropdowns: Time (Present / Past / Future) & Form (Simple / Continuous / Perfect / Perfect Continuous)
/// - "Change" button to transform only the verb configuration
/// - Bottom "Next Verb" button stepping sequentially through 2,000 verbs
class TenseScreen extends StatefulWidget {
  const TenseScreen({super.key});

  @override
  State<TenseScreen> createState() => _TenseScreenState();
}

class _TenseScreenState extends State<TenseScreen> {
  late final PronunciationService _pronunciationService;
  final TextEditingController _customController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pronunciationService = PronunciationService.instance;
    _pronunciationService.initialize();
    _pronunciationService.onStateChanged = () {
      if (mounted) setState(() {});
    };
  }

  @override
  void dispose() {
    _pronunciationService.onStateChanged = null;
    _pronunciationService.stop();
    _customController.dispose();
    super.dispose();
  }

  bool _isSlotSpeaking(String slotId) {
    return _pronunciationService.isSpeaking &&
        _pronunciationService.currentSlotId == slotId;
  }

  void _toggleSpeak(
    String text,
    String slotId,
    TenseLearningProvider provider,
  ) {
    if (_isSlotSpeaking(slotId)) {
      _pronunciationService.stop();
    } else {
      provider.markCurrentVerbTried();
      _pronunciationService.speak(text, slotId: slotId);
    }
  }

  void _showHint(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppConstants.softLavender,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _handleApplyCustomSentence(TenseLearningProvider provider) {
    _pronunciationService.stop();
    final ok = provider.applyCustomSentence(_customController.text);
    if (!ok) {
      _showHint('Type a simple sentence with an action word! 🌸');
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _handleChange(TenseLearningProvider provider) {
    _pronunciationService.stop();
    final status = provider.changeTense(
      pendingCustomText: _customController.text,
    );
    if (status == 'same') {
      _showHint('Pick a different tense from the dropdowns! 🌸');
    } else if (status == 'invalid_custom') {
      _showHint('Type a simple sentence with an action word! 🌸');
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _handleNextVerb(TenseLearningProvider provider) async {
    _pronunciationService.stop();
    _customController.clear();
    FocusScope.of(context).unfocus();
    await provider.nextVerb();
  }

  Future<void> _handlePreviousVerb(TenseLearningProvider provider) async {
    _pronunciationService.stop();
    _customController.clear();
    FocusScope.of(context).unfocus();
    await provider.previousVerb();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TenseLearningProvider>();
    final last = provider.lastSentence;
    final current = provider.currentSentence;

    return Scaffold(
      backgroundColor: AppConstants.softBlushBg,
      appBar: AppBar(
        title: const Text('Tense'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppConstants.rosePink.withAlpha(65),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (provider.currentVerbIndex > 0)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _handlePreviousVerb(provider),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 20,
                        color: AppConstants.rosePink,
                      ),
                    ),
                  ),
                Text(
                  '${provider.currentVerbNumber} / ${provider.totalVerbs}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Upper Last History Sentence (from which the new tense line was created)
                    if (last != null) ...[
                      _SentenceCard(
                        badgeText: 'Last • ${last.tenseLabel}',
                        snapshot: last,
                        isHistory: true,
                        isSpeaking: _isSlotSpeaking('last'),
                        speakTooltip: 'Pronounce last sentence',
                        onSpeakPressed: () =>
                            _toggleSpeak(last.fullSentence, 'last', provider),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppConstants.rosePink.withAlpha(25),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 14,
                                    color: AppConstants.rosePink,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verb changed',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.rosePink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // 2. Current Active Sentence Card (Starts in Simple Present)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: _SentenceCard(
                        key: ValueKey(
                          '${provider.currentVerbIndex}_${current.tenseLabel}_${current.fullSentence}',
                        ),
                        badgeText: provider.isCustomMode
                            ? 'My Line • ${current.tenseLabel}'
                            : current.tenseLabel,
                        snapshot: current,
                        isHistory: false,
                        isSpeaking: _isSlotSpeaking('current'),
                        speakTooltip: 'Pronounce current sentence',
                        onSpeakPressed: () => _toggleSpeak(
                            current.fullSentence, 'current', provider),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. Controls Card: Direct Custom Sentence Input + 2 Dropdowns + Change Button
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppConstants.softLavender.withAlpha(50),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.softLavender.withAlpha(20),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Direct Type New Line Box
                          TextField(
                            controller: _customController,
                            textInputAction: TextInputAction.done,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textDark,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Or type a new line (e.g. Lily sings sweetly.)',
                              hintStyle: const TextStyle(
                                fontSize: 13,
                                color: AppConstants.textMuted,
                                fontWeight: FontWeight.normal,
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              filled: true,
                              fillColor: AppConstants.softBlushBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: AppConstants.softLavender.withAlpha(70),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: AppConstants.softLavender.withAlpha(70),
                                ),
                              ),
                              prefixIcon: const Icon(
                                Icons.edit_rounded,
                                size: 18,
                                color: AppConstants.rosePink,
                              ),
                              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _customController,
                                builder: (context, value, _) {
                                  if (value.text.trim().isEmpty &&
                                      !provider.isCustomMode) {
                                    return const SizedBox.shrink();
                                  }
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (value.text.trim().isNotEmpty)
                                        IconButton(
                                          tooltip: 'Use typed sentence',
                                          icon: const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppConstants.mintTeal,
                                            size: 22,
                                          ),
                                          onPressed: () =>
                                              _handleApplyCustomSentence(
                                                  provider),
                                        ),
                                      IconButton(
                                        tooltip: 'Clear typed sentence',
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: AppConstants.textMuted,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          _customController.clear();
                                          provider.clearCustomSentence();
                                        },
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            onSubmitted: (_) =>
                                _handleApplyCustomSentence(provider),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              // Dropdown 1: Present, Past, Future
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(left: 4, bottom: 5),
                                      child: Text(
                                        'When?',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppConstants.textMuted,
                                        ),
                                      ),
                                    ),
                                    DropdownButtonFormField<String>(
                                      initialValue: provider.selectedPeriod,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        filled: true,
                                        fillColor: AppConstants.softBlushBg,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: AppConstants.rosePink
                                                .withAlpha(80),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: AppConstants.rosePink
                                                .withAlpha(80),
                                          ),
                                        ),
                                      ),
                                      items: TenseLearningProvider.periods
                                          .map(
                                            (p) => DropdownMenuItem(
                                              value: p,
                                              child: Text(
                                                p,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppConstants.textDark,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          provider.setSelectedPeriod(val);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Dropdown 2: 4 individual tense forms (Simple, Continuous, Perfect, Perfect Continuous)
                              Expanded(
                                flex: 6,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(left: 4, bottom: 5),
                                      child: Text(
                                        'How?',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppConstants.textMuted,
                                        ),
                                      ),
                                    ),
                                    DropdownButtonFormField<String>(
                                      initialValue: provider.selectedAspect,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFFF6F1FF),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: AppConstants.softLavender
                                                .withAlpha(90),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: AppConstants.softLavender
                                                .withAlpha(90),
                                          ),
                                        ),
                                      ),
                                      items: TenseLearningProvider.aspects
                                          .map(
                                            (a) => DropdownMenuItem(
                                              value: a,
                                              child: Text(
                                                a,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppConstants.textDark,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          provider.setSelectedAspect(val);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Change Button
                          Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _handleChange(provider),
                              child: Ink(
                                height: 52,
                                decoration: BoxDecoration(
                                  gradient: AppConstants.girlHeroGradient,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          AppConstants.rosePink.withAlpha(80),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.auto_fix_high_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Change',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),

      // 4. Bottom "Next Verb" Button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: provider.isLoading ? null : () => _handleNextVerb(provider),
              child: Ink(
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppConstants.mintSkyGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.mintTeal.withAlpha(85),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Next Verb',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Card showing a sentence with its verb configuration ALWAYS highlighted in a colorful pill
/// and a clear Indian English female voice speaker button.
class _SentenceCard extends StatelessWidget {
  final String badgeText;
  final TenseSentenceSnapshot snapshot;
  final bool isHistory;
  final bool isSpeaking;
  final String speakTooltip;
  final VoidCallback onSpeakPressed;

  const _SentenceCard({
    super.key,
    required this.badgeText,
    required this.snapshot,
    required this.isHistory,
    required this.isSpeaking,
    required this.speakTooltip,
    required this.onSpeakPressed,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isHistory
        ? AppConstants.softLavender.withAlpha(90)
        : AppConstants.rosePink.withAlpha(110);
    final bgColor = isHistory ? const Color(0xFFF6F1FF) : Colors.white;
    final badgeBg = isHistory
        ? AppConstants.softLavender.withAlpha(35)
        : AppConstants.rosePink.withAlpha(30);
    final badgeTextColor =
        isHistory ? AppConstants.softLavender : const Color(0xFFD81B60);

    final verbHighlightBg = isHistory
        ? const Color(0xFFEBDFFF)
        : const Color(0xFFFFE4EE);
    final verbHighlightBorder =
        isHistory ? AppConstants.softLavender : AppConstants.rosePink;
    final verbHighlightTextColor =
        isHistory ? const Color(0xFF5A2CA0) : const Color(0xFFB5174E);

    return Container(
      padding: EdgeInsets.all(isHistory ? 12 : 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor,
          width: isHistory ? 1.5 : 2.0,
        ),
        boxShadow: isHistory
            ? null
            : [
                BoxShadow(
                  color: AppConstants.rosePink.withAlpha(25),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: badgeTextColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  label: snapshot.fullSentence,
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: isHistory ? 18 : 22,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: isHistory
                            ? AppConstants.textDark.withAlpha(210)
                            : AppConstants.textDark,
                      ),
                      children: [
                        if (snapshot.prefix.isNotEmpty)
                          TextSpan(text: '${snapshot.prefix} '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: verbHighlightBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: verbHighlightBorder,
                                width: 1.6,
                              ),
                            ),
                            child: Text(
                              snapshot.verbPart,
                              style: TextStyle(
                                fontSize: isHistory ? 18 : 22,
                                fontWeight: FontWeight.bold,
                                color: verbHighlightTextColor,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                        TextSpan(text: snapshot.suffix),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Sound Option Button
              IconButton.filledTonal(
                tooltip: speakTooltip,
                onPressed: onSpeakPressed,
                style: IconButton.styleFrom(
                  backgroundColor: isSpeaking
                      ? AppConstants.mintTeal
                      : (isHistory
                          ? Colors.white
                          : AppConstants.rosePink.withAlpha(25)),
                  padding: const EdgeInsets.all(12),
                ),
                icon: Icon(
                  isSpeaking
                      ? Icons.volume_up_rounded
                      : Icons.volume_up_outlined,
                  size: 26,
                  color: isSpeaking
                      ? Colors.white
                      : (isHistory
                          ? AppConstants.softLavender
                          : AppConstants.rosePink),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

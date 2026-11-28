import 'package:flutter/foundation.dart';
import '../../data/models/verb_model.dart';
import '../../data/repositories/verb_repository.dart';
import '../engine/sentence_parser.dart';
import '../engine/sentence_transformation_engine.dart';
import '../engine/verb_helper.dart';

/// Represents a single rendered tense sentence with its highlighted verb phrase separated cleanly.
class TenseSentenceSnapshot {
  final String prefix;
  final String verbPart;
  final String suffix;
  final String fullSentence;
  final String period;
  final String aspect;
  final String tenseLabel;

  const TenseSentenceSnapshot({
    required this.prefix,
    required this.verbPart,
    required this.suffix,
    required this.fullSentence,
    required this.period,
    required this.aspect,
    required this.tenseLabel,
  });
}

/// Provider powering the kid-friendly Tense Learning experience across 2,000 verbs,
/// supporting custom typed sentences and JSON-persisted progress (e.g., trying #40 -> resuming at #41).
class TenseLearningProvider extends ChangeNotifier {
  static const List<String> periods = ['Present', 'Past', 'Future'];
  static const List<String> aspects = [
    'Simple',
    'Continuous',
    'Perfect',
    'Perfect Continuous',
  ];

  final VerbRepository? verbRepository;
  final VerbHelper _verbHelper = VerbHelper();
  late final SentenceParser _parser;
  late final SentenceTransformationEngine _engine;

  List<VerbModel> _verbs = [];
  int _currentVerbIndex = 0;
  bool _triedCurrentVerb = false;
  bool _isLoading = false;

  String _selectedPeriod = 'Past';
  String _selectedAspect = 'Simple';

  ParsedSentence? _customParsed;
  String? _customInputRaw;

  TenseSentenceSnapshot? _lastSentence;
  late TenseSentenceSnapshot _currentSentence;

  TenseLearningProvider({
    this.verbRepository,
    List<VerbModel>? initialVerbs,
  }) {
    _parser = SentenceParser(verbHelper: _verbHelper);
    _engine = SentenceTransformationEngine(parser: _parser, verbHelper: _verbHelper);

    if (initialVerbs != null && initialVerbs.isNotEmpty) {
      _verbs = initialVerbs;
      _verbHelper.registerVerbs(_verbs);
    } else {
      _verbs = _verbHelper.allVerbs;
    }
    _currentSentence = buildSentence(currentVerb, 'Present', 'Simple');
  }

  List<VerbModel> get verbs => _verbs;
  int get totalVerbs => _verbs.length;
  int get currentVerbIndex => _currentVerbIndex;
  int get currentVerbNumber => _currentVerbIndex + 1;
  bool get isLoading => _isLoading;
  bool get isCustomMode => _customParsed != null;
  String? get customInputRaw => _customInputRaw;
  bool get triedCurrentVerb => _triedCurrentVerb;

  VerbModel get currentVerb => _verbs[_currentVerbIndex];

  String get selectedPeriod => _selectedPeriod;
  String get selectedAspect => _selectedAspect;

  TenseSentenceSnapshot? get lastSentence => _lastSentence;
  TenseSentenceSnapshot get currentSentence => _currentSentence;

  /// Loads all 2,000 verbs, registers them for custom sentence parsing,
  /// and restores the resume verb index from JSON.
  Future<void> loadVerbs() async {
    if (verbRepository == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final loaded = await verbRepository!.getAllVerbs();
      if (loaded.isNotEmpty) {
        _verbs = loaded;
        _verbHelper.registerVerbs(_verbs);
      }
      final savedResumeIndex = await verbRepository!.getSavedVerbIndex();
      _currentVerbIndex = savedResumeIndex.clamp(0, _verbs.length - 1);
      _triedCurrentVerb = false;
      _customParsed = null;
      _customInputRaw = null;
      _lastSentence = null;
      _currentSentence = buildSentence(currentVerb, 'Present', 'Simple');
    } catch (_) {
      // Keep fallback in memory on transient errors
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedPeriod(String period) {
    if (!periods.contains(period)) return;
    _selectedPeriod = period;
    notifyListeners();
  }

  void setSelectedAspect(String aspect) {
    if (!aspects.contains(aspect)) return;
    _selectedAspect = aspect;
    notifyListeners();
  }

  /// Loads a user-typed custom sentence directly into [currentSentence]
  /// with its verb configuration highlighted, clearing previous history.
  /// Returns false if the typed line could not be parsed as a valid sentence.
  bool applyCustomSentence(String rawText) {
    final clean = rawText.trim();
    if (clean.isEmpty) return false;

    final parsed = _parser.parse(clean);
    if (parsed == null) return false;

    _customParsed = parsed;
    _customInputRaw = clean;
    _lastSentence = null;
    _currentSentence = _snapshotFromParsedOriginal(parsed);
    notifyListeners();
    return true;
  }

  /// Clears custom typed mode and restores the active guided verb in Simple Present.
  void clearCustomSentence() {
    if (_customParsed == null && _customInputRaw == null) return;
    _customParsed = null;
    _customInputRaw = null;
    _lastSentence = null;
    _currentSentence = buildSentence(currentVerb, 'Present', 'Simple');
    notifyListeners();
  }

  /// Marks the active guided verb as tried so that if the user closes and reopens
  /// the app after practicing verb N (e.g. 40/2000), it resumes from verb N+1 (41/2000).
  Future<void> markCurrentVerbTried() async {
    if (_verbs.isEmpty || _customParsed != null) return;
    _triedCurrentVerb = true;
    final nextResumeIndex = (_currentVerbIndex + 1) % _verbs.length;
    try {
      await verbRepository?.saveVerbProgress(
        currentIndex: _currentVerbIndex,
        resumeIndex: nextResumeIndex,
        triedCurrentVerb: true,
      );
    } catch (_) {}
  }

  /// Transforms the current sentence (or a newly typed [pendingCustomText]) into the
  /// selected Period + Aspect. Moves the previous line UP into [lastSentence] (history)
  /// and highlights the new verb configuration below.
  ///
  /// Returns `'changed'`, `'same'`, or `'invalid_custom'`.
  String changeTense({String? pendingCustomText}) {
    final typed = pendingCustomText?.trim() ?? '';

    // If the user typed a fresh custom line directly without clicking Apply first,
    // parse it and set it as the starting Last History sentence before converting!
    if (typed.isNotEmpty && typed != (_customInputRaw ?? '')) {
      final parsed = _parser.parse(typed);
      if (parsed == null) {
        return 'invalid_custom';
      }
      _customParsed = parsed;
      _customInputRaw = typed;
      _currentSentence = _snapshotFromParsedOriginal(parsed);
    }

    if (_selectedPeriod == _currentSentence.period &&
        _selectedAspect == _currentSentence.aspect) {
      return 'same';
    }

    final TenseSentenceSnapshot nextSnapshot;
    if (_customParsed != null) {
      nextSnapshot = _buildCustomSnapshot(
        _customParsed!,
        _selectedPeriod,
        _selectedAspect,
      );
    } else {
      nextSnapshot = buildSentence(
        currentVerb,
        _selectedPeriod,
        _selectedAspect,
      );
      markCurrentVerbTried();
    }

    _lastSentence = _currentSentence;
    _currentSentence = nextSnapshot;
    notifyListeners();
    return 'changed';
  }

  /// Advances sequentially to the next verb out of 2,000, clears custom text/history,
  /// resets to Simple Present, and saves the new index.
  Future<void> nextVerb() async {
    if (_verbs.isEmpty) return;
    _currentVerbIndex = (_currentVerbIndex + 1) % _verbs.length;
    _triedCurrentVerb = false;
    _customParsed = null;
    _customInputRaw = null;
    _lastSentence = null;
    _currentSentence = buildSentence(currentVerb, 'Present', 'Simple');
    notifyListeners();
    await _persistActiveIndex();
  }

  /// Steps back to the previous verb cleanly.
  Future<void> previousVerb() async {
    if (_verbs.isEmpty) return;
    _currentVerbIndex = (_currentVerbIndex - 1 + _verbs.length) % _verbs.length;
    _triedCurrentVerb = false;
    _customParsed = null;
    _customInputRaw = null;
    _lastSentence = null;
    _currentSentence = buildSentence(currentVerb, 'Present', 'Simple');
    notifyListeners();
    await _persistActiveIndex();
  }

  Future<void> _persistActiveIndex() async {
    try {
      await verbRepository?.saveVerbProgress(
        currentIndex: _currentVerbIndex,
        resumeIndex: _currentVerbIndex,
        triedCurrentVerb: false,
      );
    } catch (_) {}
  }

  TenseSentenceSnapshot _snapshotFromParsedOriginal(ParsedSentence parsed) {
    final (period, aspect, label) = parsed.detectTense();
    final rem = parsed.remainder.trim();
    final punct = parsed.punctuation;
    final suffix = rem.isEmpty ? punct : ' $rem$punct';

    // Handle question syntax cleanly where auxiliary precedes subject
    if (parsed.isInterrogative && parsed.auxiliary.isNotEmpty) {
      final auxCap = parsed.auxiliary.substring(0, 1).toUpperCase() +
          parsed.auxiliary.substring(1);
      final subjLower = parsed.subject.toLowerCase() == 'i'
          ? 'I'
          : parsed.subject.toLowerCase();
      final token = parsed.matchedVerbToken.isNotEmpty
          ? parsed.matchedVerbToken
          : parsed.verb.v1;
      final vp = '$auxCap $subjLower $token';
      return TenseSentenceSnapshot(
        prefix: '',
        verbPart: vp,
        suffix: suffix,
        fullSentence: '$vp$suffix',
        period: period,
        aspect: aspect,
        tenseLabel: label,
      );
    }

    final vp = parsed.originalVerbPhrase;
    return TenseSentenceSnapshot(
      prefix: parsed.subject,
      verbPart: vp,
      suffix: suffix,
      fullSentence: '${parsed.subject} $vp$suffix',
      period: period,
      aspect: aspect,
      tenseLabel: label,
    );
  }

  TenseSentenceSnapshot _buildCustomSnapshot(
    ParsedSentence parsed,
    String period,
    String aspect,
  ) {
    if (!parsed.isNegative && !parsed.isInterrogative) {
      final model = VerbModel(
        v1: parsed.verb.v1,
        v2: parsed.verb.v2,
        v3: parsed.verb.v3,
        vIng: parsed.verb.vIng,
        vS: parsed.verb.vS,
        isRegular: parsed.verb.isRegular,
        subject: parsed.subject,
        remainder: parsed.remainder,
        isThirdPersonSingular: parsed.isThirdPersonSingular,
        definition: parsed.verb.definition,
        example: parsed.originalSentence,
      );
      return buildSentence(model, period, aspect);
    }

    // Use engine for negative & interrogative custom sentences
    final targetId = _calculateTenseId(period, aspect);
    final res = _engine.transform(
      inputSentence: parsed.originalSentence,
      targetTenseId: targetId,
      forceNegative: parsed.isNegative,
      forceQuestion: parsed.isInterrogative,
    );

    final full = res.transformedSentence;
    final punct = parsed.isInterrogative ? '?' : '.';
    final rem = parsed.remainder.trim();
    final suffix = rem.isEmpty ? punct : ' $rem$punct';

    String prefix = '';
    String verbPart = full;
    if (full.endsWith(suffix)) {
      final withoutSuffix = full.substring(0, full.length - suffix.length);
      if (!parsed.isInterrogative &&
          withoutSuffix.toLowerCase().startsWith('${parsed.subject.toLowerCase()} ')) {
        prefix = withoutSuffix.substring(0, parsed.subject.length);
        verbPart = withoutSuffix.substring(parsed.subject.length + 1);
      } else {
        verbPart = withoutSuffix;
      }
    }

    return TenseSentenceSnapshot(
      prefix: prefix,
      verbPart: verbPart,
      suffix: suffix,
      fullSentence: full,
      period: period,
      aspect: aspect,
      tenseLabel: res.targetTenseName,
    );
  }

  static String _calculateTenseId(String period, String aspect) {
    final p = period.trim().toLowerCase();
    final a = aspect.trim().toLowerCase().replaceAll(' ', '_');
    return a == 'simple' ? 'simple_$p' : '${p}_$a';
  }

  /// Builds a grammatically accurate sentence for any of the 12 tenses
  /// with exact verb configuration boundaries isolated for continuous highlighting.
  static TenseSentenceSnapshot buildSentence(
    VerbModel verb,
    String period,
    String aspect,
  ) {
    final subject = verb.subject.trim().isEmpty ? 'Lily' : verb.subject.trim();
    final isI = subject.toLowerCase() == 'i';
    final is3ps = verb.isThirdPersonSingular;

    String verbPart;
    String tenseLabel;

    switch ('$period|$aspect') {
      case 'Present|Simple':
        verbPart = is3ps ? verb.vS : verb.v1;
        tenseLabel = 'Simple Present';
        break;
      case 'Present|Continuous':
        final aux = isI ? 'am' : (is3ps ? 'is' : 'are');
        verbPart = '$aux ${verb.vIng}';
        tenseLabel = 'Present Continuous';
        break;
      case 'Present|Perfect':
        final aux = is3ps ? 'has' : 'have';
        verbPart = '$aux ${verb.v3}';
        tenseLabel = 'Present Perfect';
        break;
      case 'Present|Perfect Continuous':
        final aux = is3ps ? 'has been' : 'have been';
        verbPart = '$aux ${verb.vIng}';
        tenseLabel = 'Present Perfect Continuous';
        break;

      case 'Past|Simple':
        verbPart = verb.v2;
        tenseLabel = 'Simple Past';
        break;
      case 'Past|Continuous':
        final aux = (isI || is3ps) ? 'was' : 'were';
        verbPart = '$aux ${verb.vIng}';
        tenseLabel = 'Past Continuous';
        break;
      case 'Past|Perfect':
        verbPart = 'had ${verb.v3}';
        tenseLabel = 'Past Perfect';
        break;
      case 'Past|Perfect Continuous':
        verbPart = 'had been ${verb.vIng}';
        tenseLabel = 'Past Perfect Continuous';
        break;

      case 'Future|Simple':
        verbPart = 'will ${verb.v1}';
        tenseLabel = 'Simple Future';
        break;
      case 'Future|Continuous':
        verbPart = 'will be ${verb.vIng}';
        tenseLabel = 'Future Continuous';
        break;
      case 'Future|Perfect':
        verbPart = 'will have ${verb.v3}';
        tenseLabel = 'Future Perfect';
        break;
      case 'Future|Perfect Continuous':
      default:
        verbPart = 'will have been ${verb.vIng}';
        tenseLabel = 'Future Perfect Continuous';
        break;
    }

    final cleanRem = verb.remainder.trim();
    final suffix = cleanRem.isEmpty ? '.' : ' $cleanRem.';
    final fullSentence = '$subject $verbPart$suffix';

    return TenseSentenceSnapshot(
      prefix: subject,
      verbPart: verbPart,
      suffix: suffix,
      fullSentence: fullSentence,
      period: period,
      aspect: aspect,
      tenseLabel: tenseLabel,
    );
  }
}

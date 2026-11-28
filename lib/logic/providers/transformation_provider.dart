import 'package:flutter/foundation.dart';
import '../../data/models/sentence_model.dart';
import '../../data/repositories/sentence_repository.dart';
import '../engine/sentence_transformation_engine.dart';

/// Provider managing interactive sentence transformation workflows,
/// two-step tense selection (Period + Aspect), and rich sentence repository integration.
class TransformationProvider extends ChangeNotifier {
  final SentenceTransformationEngine _engine;
  final SentenceRepository? sentenceRepository;

  String _inputSentence = 'I read a book.';
  String get inputSentence => _inputSentence;

  // 2-Step Tense Selection: Period ('Present', 'Past', 'Future')
  String _selectedPeriod = 'Present';
  String get selectedPeriod => _selectedPeriod;

  // 2-Step Tense Selection: Aspect ('Simple', 'Continuous', 'Perfect', 'Perfect Continuous')
  String _selectedAspect = 'Continuous';
  String get selectedAspect => _selectedAspect;

  String _targetTenseId = 'present_continuous';
  String get targetTenseId => _targetTenseId;

  TransformationResult? _currentResult;
  TransformationResult? get currentResult => _currentResult;

  EvaluationResult? _evaluationResult;
  EvaluationResult? get evaluationResult => _evaluationResult;

  bool _isEvaluating = false;
  bool get isEvaluating => _isEvaluating;

  List<TransformationSentenceModel> _sentences = [];
  List<TransformationSentenceModel> get sentences => _sentences;

  List<String> _categories = [];
  List<String> get categories => _categories;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  TransformationProvider({
    SentenceTransformationEngine? engine,
    this.sentenceRepository,
  }) : _engine = engine ?? SentenceTransformationEngine() {
    _targetTenseId = calculateTenseId(_selectedPeriod, _selectedAspect);
    generateTransformation();
  }

  /// Calculates the 12-tense identifier from Period and Aspect.
  static String calculateTenseId(String period, String aspect) {
    final p = period.trim().toLowerCase();
    final a = aspect.trim().toLowerCase().replaceAll(' ', '_');

    if (a == 'simple') {
      return 'simple_$p';
    } else {
      return '${p}_$a';
    }
  }

  /// Parses a tense identifier back into Period and Aspect components.
  static (String period, String aspect) parsePeriodAndAspect(String tenseId) {
    switch (tenseId) {
      case 'simple_present':
        return ('Present', 'Simple');
      case 'present_continuous':
        return ('Present', 'Continuous');
      case 'present_perfect':
        return ('Present', 'Perfect');
      case 'present_perfect_continuous':
        return ('Present', 'Perfect Continuous');
      case 'simple_past':
        return ('Past', 'Simple');
      case 'past_continuous':
        return ('Past', 'Continuous');
      case 'past_perfect':
        return ('Past', 'Perfect');
      case 'past_perfect_continuous':
        return ('Past', 'Perfect Continuous');
      case 'simple_future':
        return ('Future', 'Simple');
      case 'future_continuous':
        return ('Future', 'Continuous');
      case 'future_perfect':
        return ('Future', 'Perfect');
      case 'future_perfect_continuous':
        return ('Future', 'Perfect Continuous');
      default:
        return ('Present', 'Simple');
    }
  }

  /// Loads sentences and categories from the offline JSON repository.
  Future<void> loadSentences() async {
    if (sentenceRepository == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await sentenceRepository!.getCategories();
      _sentences = await sentenceRepository!.getSentences(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
      );
    } catch (_) {
      // Keep existing memory state on error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Filters sentences by category.
  Future<void> setCategory(String category) async {
    _selectedCategory = category;
    if (sentenceRepository != null) {
      _isLoading = true;
      notifyListeners();
      try {
        _sentences = await sentenceRepository!.getSentences(
          category: category == 'All' ? null : category,
        );
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    } else {
      notifyListeners();
    }
  }

  /// Selects a sentence model from the repository.
  void selectSentence(TransformationSentenceModel model) {
    _inputSentence = model.sentence;
    _evaluationResult = null;
    generateTransformation();
  }

  /// Saves a custom user-entered sentence to offline JSON storage.
  Future<void> saveCustomSentence(String sentenceText) async {
    final clean = sentenceText.trim();
    if (clean.isEmpty || sentenceRepository == null) return;

    final parsed = _engine.parser.parse(clean);
    final subject = parsed?.subject ?? 'Subject';
    final verb = parsed?.verb.v1 ?? 'verb';
    final type = parsed?.isInterrogative == true
        ? 'interrogative'
        : (parsed?.isNegative == true ? 'negative' : 'affirmative');

    final newSentence = TransformationSentenceModel(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      sentence: clean,
      category: 'My Sentences',
      baseTense: 'simple_present',
      subject: subject,
      verb: verb,
      type: type,
      isCustom: true,
    );

    await sentenceRepository!.addCustomSentence(newSentence);
    await loadSentences();
    _inputSentence = clean;
    _evaluationResult = null;
    generateTransformation();
  }

  /// Deletes a custom sentence by ID.
  Future<void> deleteCustomSentence(String id) async {
    if (sentenceRepository == null) return;
    await sentenceRepository!.deleteCustomSentence(id);
    await loadSentences();
  }

  /// Sets the input sentence directly.
  void setInputSentence(String sentence) {
    _inputSentence = sentence;
    _evaluationResult = null;
    generateTransformation();
  }

  /// Updates the Period component ('Present', 'Past', 'Future').
  void setPeriod(String period) {
    _selectedPeriod = period;
    _targetTenseId = calculateTenseId(_selectedPeriod, _selectedAspect);
    _evaluationResult = null;
    generateTransformation();
  }

  /// Updates the Aspect component ('Simple', 'Continuous', 'Perfect', 'Perfect Continuous').
  void setAspect(String aspect) {
    _selectedAspect = aspect;
    _targetTenseId = calculateTenseId(_selectedPeriod, _selectedAspect);
    _evaluationResult = null;
    generateTransformation();
  }

  /// Sets both Period and Aspect together.
  void setPeriodAndAspect(String period, String aspect) {
    _selectedPeriod = period;
    _selectedAspect = aspect;
    _targetTenseId = calculateTenseId(_selectedPeriod, _selectedAspect);
    _evaluationResult = null;
    generateTransformation();
  }

  /// Updates target tense directly (syncs Period and Aspect).
  void setTargetTense(String tenseId) {
    _targetTenseId = tenseId;
    final (p, a) = parsePeriodAndAspect(tenseId);
    _selectedPeriod = p;
    _selectedAspect = a;
    _evaluationResult = null;
    generateTransformation();
  }

  /// Recomputes the transformation for the current sentence and target tense.
  void generateTransformation() {
    if (_inputSentence.trim().isEmpty) return;
    _currentResult = _engine.transform(
      inputSentence: _inputSentence,
      targetTenseId: _targetTenseId,
    );
    notifyListeners();
  }

  /// Submits and evaluates a child's written sentence.
  EvaluationResult checkAnswer(String childAnswer) {
    _isEvaluating = true;
    notifyListeners();

    _evaluationResult = _engine.checkChildAnswer(
      inputSentence: _inputSentence,
      targetTenseId: _targetTenseId,
      childAnswer: childAnswer,
    );

    _isEvaluating = false;
    notifyListeners();
    return _evaluationResult!;
  }

  void resetEvaluation() {
    _evaluationResult = null;
    notifyListeners();
  }
}

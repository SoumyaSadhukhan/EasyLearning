import 'package:flutter/foundation.dart';
import '../../data/models/tense_model.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/tense_repository.dart';

/// Provider managing all 12 English tenses, filters, and mastery status.
class TenseProvider extends ChangeNotifier {
  final TenseRepository tenseRepository;
  final ProgressRepository progressRepository;

  List<TenseModel> _tenses = [];
  List<TenseModel> get tenses => _tenses;

  String _selectedPeriod = 'All'; // 'All', 'Present', 'Past', 'Future'
  String get selectedPeriod => _selectedPeriod;

  List<String> _masteredTenseIds = [];
  List<String> get masteredTenseIds => _masteredTenseIds;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  TenseProvider({
    required this.tenseRepository,
    required this.progressRepository,
  });

  Future<void> loadTenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tenses = await tenseRepository.getAllTenses();
      final progress = await progressRepository.getProgress();
      _masteredTenseIds = progress.masteredTopics;
    } catch (e) {
      debugPrint('[TenseProvider] Error loading tenses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  List<TenseModel> get filteredTenses {
    if (_selectedPeriod == 'All') return _tenses;
    return _tenses
        .where((t) => t.timePeriod.toLowerCase() == _selectedPeriod.toLowerCase())
        .toList();
  }

  bool isTenseMastered(String tenseId) {
    return _masteredTenseIds.contains(tenseId);
  }
}

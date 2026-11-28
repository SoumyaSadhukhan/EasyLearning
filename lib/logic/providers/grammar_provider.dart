import 'package:flutter/foundation.dart';
import '../../data/models/grammar_model.dart';
import '../../data/repositories/grammar_repository.dart';
import '../../data/repositories/progress_repository.dart';

/// Provider managing grammar topic lessons and completion tracking.
class GrammarProvider extends ChangeNotifier {
  final GrammarRepository grammarRepository;
  final ProgressRepository progressRepository;

  List<GrammarTopicModel> _topics = [];
  List<GrammarTopicModel> get topics => _topics;

  List<String> _completedLessonIds = [];
  List<String> get completedLessonIds => _completedLessonIds;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  GrammarProvider({
    required this.grammarRepository,
    required this.progressRepository,
  });

  Future<void> loadTopics() async {
    _isLoading = true;
    notifyListeners();

    try {
      _topics = await grammarRepository.getTopics();
      final progress = await progressRepository.getProgress();
      _completedLessonIds = progress.completedLessons;
    } catch (e) {
      debugPrint('[GrammarProvider] Error loading topics: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  List<GrammarTopicModel> get filteredTopics {
    if (_searchQuery.isEmpty) return _topics;
    return _topics.where((t) {
      return t.title.toLowerCase().contains(_searchQuery) ||
          t.summary.toLowerCase().contains(_searchQuery) ||
          t.category.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  bool isTopicCompleted(String topicId) {
    return _completedLessonIds.contains(topicId);
  }

  Future<bool> completeLesson(String topicId) async {
    final recorded = await progressRepository.markLessonCompleted(topicId);
    if (recorded) {
      _completedLessonIds.add(topicId);
      notifyListeners();
    }
    return recorded;
  }
}

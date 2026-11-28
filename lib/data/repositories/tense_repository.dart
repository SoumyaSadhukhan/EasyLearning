import '../../core/config/app_config.dart';
import '../models/tense_model.dart';
import '../storage/json_storage_service.dart';

/// Repository for reading all 12 English tenses and formulas.
class TenseRepository {
  final JsonStorageService storage;
  List<TenseModel>? _cachedTenses;

  TenseRepository({required this.storage});

  Future<List<TenseModel>> getAllTenses({bool forceRefresh = false}) async {
    if (_cachedTenses != null && !forceRefresh) {
      return _cachedTenses!;
    }

    final data = await storage.readJson(AppConfig.fileTense);
    final rawList = data['tenses'] as List<dynamic>? ?? [];
    _cachedTenses = rawList
        .map((t) => TenseModel.fromJson(t as Map<String, dynamic>))
        .toList();
    return _cachedTenses!;
  }

  Future<List<TenseModel>> getTensesByPeriod(String timePeriod) async {
    final all = await getAllTenses();
    return all.where((t) => t.timePeriod.toLowerCase() == timePeriod.toLowerCase()).toList();
  }

  Future<TenseModel?> getTenseById(String id) async {
    final all = await getAllTenses();
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }
}

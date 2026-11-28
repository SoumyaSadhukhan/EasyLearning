import 'package:flutter/foundation.dart';
import '../../data/models/settings_model.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/storage/storage_manager.dart';

/// Provider managing user preferences, child mode, themes, and backup import/export.
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository settingsRepository;

  SettingsModel _settings = const SettingsModel(
    soundEffectsEnabled: true,
    hapticFeedbackEnabled: true,
    childFriendlyMode: true,
    fontSizeScale: 1.0,
    appTheme: 'colorful',
    dailyReminderEnabled: true,
  );

  SettingsModel get settings => _settings;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  SettingsProvider({required this.settingsRepository});

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await settingsRepository.getSettings();
    } catch (e) {
      debugPrint('[SettingsProvider] Error loading settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateSettings({
    bool? soundEffects,
    bool? haptics,
    bool? childMode,
    double? fontScale,
    String? theme,
  }) async {
    final updated = _settings.copyWith(
      soundEffectsEnabled: soundEffects,
      hapticFeedbackEnabled: haptics,
      childFriendlyMode: childMode,
      fontSizeScale: fontScale,
      appTheme: theme,
    );

    _settings = await settingsRepository.updateSettings(updated);
    notifyListeners();
  }

  /// Exports all data to a local JSON structure.
  Future<Map<String, dynamic>> exportData() async {
    return StorageManager.instance.storage.exportAllData();
  }

  /// Imports and overwrites data from a local JSON structure.
  Future<bool> importData(Map<String, dynamic> data) async {
    final success = await StorageManager.instance.storage.importAllData(data);
    if (success) {
      await loadSettings();
    }
    return success;
  }
}

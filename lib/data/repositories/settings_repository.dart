import '../../core/config/app_config.dart';
import '../models/settings_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing local application preferences and customization.
class SettingsRepository {
  final JsonStorageService storage;

  SettingsRepository({required this.storage});

  Future<SettingsModel> getSettings() async {
    final data = await storage.readJson(AppConfig.fileSettings);
    return SettingsModel.fromJson(data);
  }

  Future<SettingsModel> updateSettings(SettingsModel settings) async {
    await storage.writeJson(AppConfig.fileSettings, settings.toJson());
    return settings;
  }
}

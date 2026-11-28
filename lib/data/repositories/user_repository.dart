import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing user profile state and streak tracking.
class UserRepository {
  final JsonStorageService storage;

  UserRepository({required this.storage});

  Future<UserModel> getUser() async {
    final data = await storage.readJson(AppConfig.fileUser);
    return UserModel.fromJson(data);
  }

  Future<UserModel> updateUser(UserModel user) async {
    await storage.writeJson(AppConfig.fileUser, user.toJson());
    return user;
  }

  Future<UserModel> addPoints(int points) async {
    final current = await getUser();
    final newPoints = current.totalPoints + points;
    final newLevel = AppConstants.calculateLevel(newPoints);

    final updated = current.copyWith(
      totalPoints: newPoints,
      level: newLevel,
    );
    await storage.writeJson(AppConfig.fileUser, updated.toJson());
    return updated;
  }

  /// Checks and updates daily active streak based on local calendar dates.
  Future<UserModel> updateDailyStreak() async {
    final user = await getUser();
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);

    if (user.lastActiveDate == today) {
      return user; // Already active today
    }

    int newStreak = user.streakDays;
    if (user.lastActiveDate.isNotEmpty) {
      try {
        final lastDate = DateTime.parse(user.lastActiveDate);
        final nowDate = DateTime.parse(today);
        final differenceInDays = nowDate.difference(lastDate).inDays;

        if (differenceInDays == 1) {
          newStreak += 1;
        } else if (differenceInDays > 1) {
          newStreak = 1; // Streak broken
        }
      } catch (_) {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    final updated = user.copyWith(
      streakDays: newStreak,
      lastActiveDate: today,
    );
    await storage.writeJson(AppConfig.fileUser, updated.toJson());
    return updated;
  }
}

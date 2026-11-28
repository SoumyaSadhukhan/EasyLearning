import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/reward_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Provider managing the child's profile, points, level, and rewards.
class UserProvider extends ChangeNotifier {
  final UserRepository userRepository;
  final RewardRepository rewardRepository;

  UserModel? _user;
  UserModel? get user => _user;

  int _pointsBalance = 0;
  int get pointsBalance => _pointsBalance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int get level => _user?.level ?? 1;
  String get levelName => AppConstants.getLevelName(level);
  double get levelProgress => AppConstants.calculateLevelProgress(_user?.totalPoints ?? 0);

  UserProvider({
    required this.userRepository,
    required this.rewardRepository,
  });

  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await userRepository.updateDailyStreak();
      _pointsBalance = await rewardRepository.getBalance();
    } catch (e) {
      debugPrint('[UserProvider] Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Awards points through the reward ledger and updates user total points.
  Future<bool> awardPoints({
    required int points,
    required String reason,
    required String sourceId,
  }) async {
    try {
      final success = await rewardRepository.awardPoints(
        points: points,
        reason: reason,
        sourceId: sourceId,
      );

      if (success) {
        _user = await userRepository.addPoints(points);
        _pointsBalance = await rewardRepository.getBalance();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('[UserProvider] Error awarding points: $e');
      return false;
    }
  }

  Future<void> updateProfile({String? displayName, String? avatarId}) async {
    if (_user == null) return;
    final updated = _user!.copyWith(
      displayName: displayName,
      avatarId: avatarId,
    );
    _user = await userRepository.updateUser(updated);
    notifyListeners();
  }
}

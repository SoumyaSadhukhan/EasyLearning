import 'package:uuid/uuid.dart';
import '../../core/config/app_config.dart';
import '../models/reward_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing user reward transactions and anti-duplicate points awarding.
class RewardRepository {
  final JsonStorageService storage;
  final Uuid uuid;

  RewardRepository({
    required this.storage,
    Uuid? uuid,
  })  : uuid = uuid ?? const Uuid();

  /// Gets current points balance.
  Future<int> getBalance() async {
    final data = await storage.readJson(AppConfig.fileRewards);
    return data['current_balance'] as int? ?? 0;
  }

  /// Gets all transaction history.
  Future<List<RewardTransactionModel>> getTransactions() async {
    final data = await storage.readJson(AppConfig.fileRewards);
    final list = data['transactions'] as List<dynamic>? ?? [];
    return list
        .map((t) => RewardTransactionModel.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  /// Awards points with anti-duplicate transaction guard using [sourceId].
  /// Returns `true` if points were successfully awarded, `false` if already claimed.
  Future<bool> awardPoints({
    required int points,
    required String reason,
    required String sourceId,
  }) async {
    final data = await storage.readJson(AppConfig.fileRewards);
    final transactions = (data['transactions'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    // Check if sourceId was already credited to prevent duplicate points
    if (sourceId.isNotEmpty) {
      final alreadyAwarded = transactions.any((t) => t['source_id'] == sourceId);
      if (alreadyAwarded) {
        return false; // Prevent duplicate reward
      }
    }

    final int currentBalance = data['current_balance'] as int? ?? 0;
    final int newBalance = currentBalance + points;
    final int lifetimeEarned = (data['lifetime_earned'] as int? ?? 0) + points;

    final newTx = RewardTransactionModel(
      id: uuid.v4(),
      timestamp: DateTime.now().toUtc().toIso8601String(),
      points: points,
      reason: reason,
      sourceId: sourceId,
      balanceAfter: newBalance,
    );

    transactions.insert(0, newTx.toJson());

    data['current_balance'] = newBalance;
    data['lifetime_earned'] = lifetimeEarned;
    data['transactions'] = transactions;

    await storage.writeJson(AppConfig.fileRewards, data);
    return true;
  }
}

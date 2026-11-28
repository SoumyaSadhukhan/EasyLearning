import '../../core/config/app_config.dart';
import '../../core/security/password_hasher.dart';
import '../models/user_model.dart';
import '../storage/json_storage_service.dart';

/// Repository managing local global authentication credentials and sessions.
class AuthRepository {
  final JsonStorageService storage;
  final PasswordHasher hasher;

  AuthRepository({
    required this.storage,
    PasswordHasher? hasher,
  }) : hasher = hasher ?? PasswordHasher();

  /// Loads current authentication state, initializing default hash if empty.
  Future<AuthModel> getAuth() async {
    final data = await storage.readJson(AppConfig.fileAuth);
    var auth = AuthModel.fromJson(data);

    // If password hash is empty (first bootstrap), compute PBKDF2 hash of default password
    if (auth.passwordHash.isEmpty) {
      final hashResult = await hasher.hashPassword(AppConfig.defaultPassword);
      auth = auth.copyWith(
        username: AppConfig.defaultUsername,
        passwordHash: hashResult.hashHex,
        salt: hashResult.saltHex,
        iterations: hashResult.iterations,
      );
      await storage.writeJson(AppConfig.fileAuth, auth.toJson());
    }

    return auth;
  }

  /// Validates entered username and plaintext password against local salted PBKDF2 hash.
  Future<bool> login(String username, String password) async {
    final auth = await getAuth();

    // Check username
    if (username.trim().toLowerCase() != auth.username.trim().toLowerCase()) {
      return false;
    }

    // Verify salted password hash
    final isValid = await hasher.verifyPassword(
      password: password,
      storedHashHex: auth.passwordHash,
      storedSaltHex: auth.salt,
      iterations: auth.iterations,
    );

    if (isValid) {
      final updated = auth.copyWith(
        isLoggedIn: true,
        lastLoginAt: DateTime.now().toUtc().toIso8601String(),
      );
      await storage.writeJson(AppConfig.fileAuth, updated.toJson());
      return true;
    }

    return false;
  }

  /// Ends the active session locally.
  Future<void> logout() async {
    final auth = await getAuth();
    final updated = auth.copyWith(isLoggedIn: false);
    await storage.writeJson(AppConfig.fileAuth, updated.toJson());
  }

  /// Changes the global password and writes new PBKDF2 hash and salt.
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    final auth = await getAuth();
    final isCurrentValid = await hasher.verifyPassword(
      password: currentPassword,
      storedHashHex: auth.passwordHash,
      storedSaltHex: auth.salt,
      iterations: auth.iterations,
    );

    if (!isCurrentValid) return false;

    final newHashResult = await hasher.hashPassword(newPassword);
    final updated = auth.copyWith(
      passwordHash: newHashResult.hashHex,
      salt: newHashResult.saltHex,
      iterations: newHashResult.iterations,
    );
    await storage.writeJson(AppConfig.fileAuth, updated.toJson());
    return true;
  }
}

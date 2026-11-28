import 'package:flutter_test/flutter_test.dart';
import 'package:easy_learning/core/security/password_hasher.dart';

void main() {
  late PasswordHasher hasher;

  setUp(() {
    hasher = PasswordHasher();
  });

  group('PasswordHasher PBKDF2-HMAC-SHA256 Tests', () {
    test('Hashes password and produces valid 64-char hex hash and salt', () async {
      const password = 'easy123';
      final result = await hasher.hashPassword(password);

      expect(result.hashHex.length, equals(64)); // 256 bits = 32 bytes = 64 hex characters
      expect(result.saltHex.length, equals(32)); // 16 bytes salt = 32 hex characters
      expect(result.iterations, equals(10000));
    });

    test('Verifies matching password successfully', () async {
      const password = 'MySecretPassword!';
      final hashResult = await hasher.hashPassword(password);

      final isValid = await hasher.verifyPassword(
        password: password,
        storedHashHex: hashResult.hashHex,
        storedSaltHex: hashResult.saltHex,
        iterations: hashResult.iterations,
      );

      expect(isValid, isTrue);
    });

    test('Rejects incorrect password', () async {
      const correctPassword = 'easy123';
      const wrongPassword = 'wrongPassword123';

      final hashResult = await hasher.hashPassword(correctPassword);

      final isValid = await hasher.verifyPassword(
        password: wrongPassword,
        storedHashHex: hashResult.hashHex,
        storedSaltHex: hashResult.saltHex,
        iterations: hashResult.iterations,
      );

      expect(isValid, isFalse);
    });

    test('Two hashes of the same password produce distinct random salts and hashes', () async {
      const password = 'test_password';
      final hash1 = await hasher.hashPassword(password);
      final hash2 = await hasher.hashPassword(password);

      expect(hash1.saltHex, isNot(equals(hash2.saltHex)));
      expect(hash1.hashHex, isNot(equals(hash2.hashHex)));
    });
  });
}

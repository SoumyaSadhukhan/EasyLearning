import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import '../config/app_config.dart';

class HashResult {
  final String hashHex;
  final String saltHex;
  final int iterations;

  const HashResult({
    required this.hashHex,
    required this.saltHex,
    required this.iterations,
  });

  Map<String, dynamic> toJson() => {
        'hash': hashHex,
        'salt': saltHex,
        'iterations': iterations,
      };

  factory HashResult.fromJson(Map<String, dynamic> json) => HashResult(
        hashHex: json['hash'] as String? ?? '',
        saltHex: json['salt'] as String? ?? '',
        iterations: json['iterations'] as int? ?? AppConfig.pbkdf2Iterations,
      );
}

/// Cryptographic password hashing and verification using PBKDF2-HMAC-SHA256.
class PasswordHasher {
  final Pbkdf2 _algorithm;

  PasswordHasher({int iterations = AppConfig.pbkdf2Iterations})
      : _algorithm = Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: iterations,
          bits: AppConfig.keyLengthBits,
        );

  /// Generates a cryptographically secure random salt.
  static List<int> generateSalt([int length = AppConfig.saltLengthBytes]) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  /// Hashes a plaintext password with PBKDF2-HMAC-SHA256.
  Future<HashResult> hashPassword(String password, {List<int>? salt}) async {
    final effectiveSalt = salt ?? generateSalt();
    final secretKey = SecretKey(utf8.encode(password));
    final derivedKey = await _algorithm.deriveKey(
      secretKey: secretKey,
      nonce: effectiveSalt,
    );
    final keyBytes = await derivedKey.extractBytes();

    return HashResult(
      hashHex: _bytesToHex(keyBytes),
      saltHex: _bytesToHex(effectiveSalt),
      iterations: AppConfig.pbkdf2Iterations,
    );
  }

  /// Verifies a plaintext password against a stored hash and salt.
  Future<bool> verifyPassword({
    required String password,
    required String storedHashHex,
    required String storedSaltHex,
    int iterations = AppConfig.pbkdf2Iterations,
  }) async {
    try {
      final salt = _hexToBytes(storedSaltHex);
      final customAlgo = (iterations == AppConfig.pbkdf2Iterations)
          ? _algorithm
          : Pbkdf2(
              macAlgorithm: Hmac.sha256(),
              iterations: iterations,
              bits: AppConfig.keyLengthBits,
            );

      final secretKey = SecretKey(utf8.encode(password));
      final derivedKey = await customAlgo.deriveKey(
        secretKey: secretKey,
        nonce: salt,
      );
      final keyBytes = await derivedKey.extractBytes();
      final computedHashHex = _bytesToHex(keyBytes);

      // Constant-time comparison to prevent timing attacks
      return _secureCompare(computedHashHex, storedHashHex);
    } catch (_) {
      return false;
    }
  }

  static String _bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static List<int> _hexToBytes(String hex) {
    final cleanHex = hex.trim();
    final result = <int>[];
    for (var i = 0; i < cleanHex.length; i += 2) {
      result.add(int.parse(cleanHex.substring(i, i + 2), radix: 16));
    }
    return result;
  }

  static bool _secureCompare(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}

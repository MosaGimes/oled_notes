import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';

/// Handles PIN hashing, AES-256 Hive encryption keys, and biometric auth.
class SecurityService {
  SecurityService({
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuth,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _localAuth = localAuth ?? LocalAuthentication();

  static const String _hiveKeyName = 'oled_notes_hive_aes_key_v1';
  static const String _pinSalt = 'oled_notes_static_salt_v1';

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuth;

  String hashPin(String pin) {
    final bytes = utf8.encode('$_pinSalt::$pin');
    return sha256.convert(bytes).toString();
  }

  bool verifyPin(String pin, String? storedHash) {
    if (storedHash == null || storedHash.isEmpty) return false;
    return hashPin(pin) == storedHash;
  }

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateBiometric({required String reason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }

  /// Retrieves or creates a 256-bit AES key stored in the OS keychain/keystore.
  Future<HiveAesCipher> getOrCreateHiveCipher() async {
    final existing = await _secureStorage.read(key: _hiveKeyName);
    if (existing != null && existing.isNotEmpty) {
      return HiveAesCipher(base64Url.decode(existing));
    }
    final key = Hive.generateSecureKey();
    await _secureStorage.write(
      key: _hiveKeyName,
      value: base64UrlEncode(key),
    );
    return HiveAesCipher(key);
  }
}

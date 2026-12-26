import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../core/storage/secure_store.dart';

class ParentAccessRepository {
  ParentAccessRepository({SecureStore? storage})
    : _storage = storage ?? FlutterSecureStore();

  static const _verifierKey = 'parent_access_verifier_v1';
  static const _legacyPinKey = 'parent_access_pin';
  static const _iterations = 120000;
  final SecureStore _storage;
  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );

  Future<bool> isConfigured() async =>
      await _storage.read(key: _verifierKey) != null ||
      await _storage.read(key: _legacyPinKey) != null;

  Future<bool> verifyOrCreate(String pin, {String? confirmation}) async {
    final verifier = await _storage.read(key: _verifierKey);
    if (verifier != null) return _matches(verifier, pin);

    final legacyPin = await _storage.read(key: _legacyPinKey);
    if (legacyPin != null) {
      if (legacyPin != pin) return false;
      await _storeVerifier(pin);
      await _storage.delete(key: _legacyPinKey);
      return true;
    }

    if (confirmation == null || pin != confirmation) {
      return false;
    }
    await _storeVerifier(pin);
    return true;
  }

  Future<void> _storeVerifier(String pin) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _derive(pin, salt);
    await _storage.write(
      key: _verifierKey,
      value: jsonEncode({
        'version': 1,
        'iterations': _iterations,
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
      }),
    );
  }

  Future<bool> _matches(String encoded, String pin) async {
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic> ||
        decoded['version'] != 1 ||
        decoded['iterations'] != _iterations ||
        decoded['salt'] is! String ||
        decoded['hash'] is! String) {
      throw const FormatException('Parent access data is invalid.');
    }
    final salt = base64Decode(decoded['salt'] as String);
    final expected = base64Decode(decoded['hash'] as String);
    final actual = await _derive(pin, salt);
    if (expected.length != actual.length) return false;
    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= expected[i] ^ actual[i];
    }
    return difference == 0;
  }

  Future<List<int>> _derive(String pin, List<int> salt) async {
    final key = await _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );
    return key.extractBytes();
  }
}

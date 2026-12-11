import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'token';

  Future<void> createLocalSession() {
    final random = Random.secure();
    final token = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<bool> hasSession() async => await readToken() != null;

  Future<void> clear() => _storage.delete(key: _tokenKey);
}

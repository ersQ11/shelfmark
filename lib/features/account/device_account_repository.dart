import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'account_repository.dart';
import 'account_settings.dart';

class DeviceAccountRepository implements AccountRepository {
  const DeviceAccountRepository(this.store, this.prefs);
  final SecureStore store;
  final SharedPreferences prefs;

  @override
  Future<bool> hasSession() async {
    try {
      return await store.hasSession();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (email.toLowerCase() != 'reader@example.com' ||
        password != 'shelfmark') {
      throw const UnauthorizedException();
    }
    try {
      await store.createLocalSession();
    } on PlatformException {
      throw const BadResponseException('Secure storage is unavailable');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await store.clear();
    } on PlatformException {
      throw const BadResponseException('Secure storage is unavailable');
    }
  }

  @override
  AccountSettings readSettings() => AccountSettings.fromJson({
    'dark': prefs.getBool('dark'),
    'filter': prefs.getString('filter'),
    'photoPath': prefs.getString('photoPath'),
  });

  @override
  Future<void> saveSettings(AccountSettings settings) async {
    for (final MapEntry(:key, :value) in settings.toJson().entries) {
      final saved = switch (value) {
        final bool value => await prefs.setBool(key, value),
        final String value => await prefs.setString(key, value),
        _ => await prefs.remove(key),
      };
      if (!saved) {
        throw const BadResponseException('Could not save preferences');
      }
    }
  }
}

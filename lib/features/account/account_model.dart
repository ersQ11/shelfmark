import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'account_repository.dart';
import 'account_settings.dart';

class AccountModel extends ChangeNotifier {
  AccountModel(
    this.repository, {
    required this.signedIn,
    required this.settings,
  });

  final AccountRepository repository;
  bool signedIn;
  AccountSettings settings;
  bool _busy = false;
  bool _clearingExpiredSession = false;
  bool get busy => _busy || _clearingExpiredSession;
  ApiException? error;

  Future<void> signIn(String email, String password) => _perform(() async {
    await repository.signIn(email, password);
    signedIn = true;
  });

  Future<void> signOut({bool expired = false}) async {
    if (expired) {
      if (!signedIn) return;
      _clearingExpiredSession = true;
      signedIn = false;
      error = const UnauthorizedException();
      notifyListeners();
      try {
        await repository.signOut();
      } on ApiException catch (failure) {
        error = failure;
      } finally {
        _clearingExpiredSession = false;
        notifyListeners();
      }
      return;
    }
    await _perform(() async {
      await repository.signOut();
      signedIn = false;
    });
  }

  Future<void> setSettings(AccountSettings value) => _perform(() async {
    await repository.saveSettings(value);
    settings = value;
  });

  Future<void> _perform(Future<void> Function() operation) async {
    if (busy) return;
    _busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}

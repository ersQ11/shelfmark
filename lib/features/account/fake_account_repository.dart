import '../../core/api/api_exception.dart';
import 'account_repository.dart';
import 'account_settings.dart';

class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({this.signedIn = false});
  bool signedIn;
  AccountSettings settings = const AccountSettings();
  ApiException? nextError;

  void _check() {
    final failure = nextError;
    nextError = null;
    if (failure != null) throw failure;
  }

  @override
  Future<bool> hasSession() async => signedIn;

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    if (email.toLowerCase() != 'reader@example.com' ||
        password != 'shelfmark') {
      throw const UnauthorizedException();
    }
    signedIn = true;
  }

  @override
  Future<void> signOut() async {
    _check();
    signedIn = false;
  }

  @override
  AccountSettings readSettings() => settings;

  @override
  Future<void> saveSettings(AccountSettings settings) async {
    _check();
    this.settings = settings;
  }
}

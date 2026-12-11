import 'account_settings.dart';

abstract interface class AccountRepository {
  Future<bool> hasSession();
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  AccountSettings readSettings();
  Future<void> saveSettings(AccountSettings settings);
}

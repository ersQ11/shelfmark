import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelfmark/core/storage/secure_store.dart';
import 'package:shelfmark/features/account/device_account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmark/core/api/api_exception.dart';
import 'package:shelfmark/features/account/account_model.dart';
import 'package:shelfmark/features/account/account_settings.dart';
import 'package:shelfmark/features/account/fake_account_repository.dart';
import 'package:shelfmark/features/shelf/reading_status.dart';

class SlowSignOutRepository extends FakeAccountRepository {
  SlowSignOutRepository() : super(signedIn: true);

  final clearing = Completer<void>();

  @override
  Future<void> signOut() async {
    await clearing.future;
    await super.signOut();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'expired session cleanup cannot erase a newly signed-in session',
    () async {
      final repository = SlowSignOutRepository();
      final model = AccountModel(
        repository,
        signedIn: true,
        settings: repository.readSettings(),
      );
      final expiring = model.signOut(expired: true);
      expect(model.signedIn, isFalse);
      expect(model.busy, isTrue);
      await model.signIn('reader@example.com', 'shelfmark');
      expect(model.signedIn, isFalse);
      repository.clearing.complete();
      await expiring;
      await model.signIn('reader@example.com', 'shelfmark');
      expect(model.signedIn, isTrue);
      expect(await repository.hasSession(), isTrue);
      model.dispose();
    },
  );

  test(
    'device repository reloads session and settings and clears the token',
    () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const store = SecureStore();
      final initial = DeviceAccountRepository(store, prefs);
      await initial.signIn('reader@example.com', 'shelfmark');
      await initial.saveSettings(
        const AccountSettings(
          dark: true,
          filter: ReadingStatus.reading,
          photoPath: '/documents/profile-photo',
        ),
      );
      final reloaded = DeviceAccountRepository(store, prefs);
      expect(await reloaded.hasSession(), isTrue);
      expect(reloaded.readSettings().toJson(), initial.readSettings().toJson());
      expect(reloaded.readSettings().filter, ReadingStatus.reading);
      expect(prefs.containsKey('token'), isFalse);
      await reloaded.signOut();
      expect(await initial.hasSession(), isFalse);
    },
  );

  test('settings round-trip and validate persisted types', () {
    const settings = AccountSettings(
      dark: true,
      filter: ReadingStatus.finished,
    );
    expect(
      AccountSettings.fromJson(settings.toJson()).filter,
      ReadingStatus.finished,
    );
    expect(
      () => AccountSettings.fromJson({'dark': 'yes'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('sign in and sign out update persisted session', () async {
    final repo = FakeAccountRepository();
    final model = AccountModel(
      repo,
      signedIn: false,
      settings: repo.readSettings(),
    );
    await model.signIn('reader@example.com', 'shelfmark');
    expect(model.signedIn, isTrue);
    expect(await repo.hasSession(), isTrue);
    await model.signOut();
    expect(await repo.hasSession(), isFalse);
    expect(model.signedIn, isFalse);
  });

  test('an offline sign-in leaves the app locked', () async {
    final repo = FakeAccountRepository()
      ..nextError = const NoConnectionException();
    final model = AccountModel(
      repo,
      signedIn: false,
      settings: repo.readSettings(),
    );
    await model.signIn('reader@example.com', 'shelfmark');
    expect(model.error, isA<NoConnectionException>());
    expect(model.signedIn, isFalse);
  });
}

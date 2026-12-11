import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/ui/shelfmark_app.dart';
import 'features/account/account_model.dart';
import 'features/account/device_account_repository.dart';
import 'features/catalogue/book_cache.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore();
  final prefs = await SharedPreferences.getInstance();
  final account = DeviceAccountRepository(store, prefs);
  final signedIn = await account.hasSession();
  final settings = account.readSettings();
  final directory = await getApplicationDocumentsDirectory();
  final origin = Uri.tryParse(Env.shelfOrigin);
  final allowShelf =
      origin != null &&
      origin.hasAuthority &&
      (origin.scheme == 'https' ||
          (kDebugMode && origin.scheme == 'http' && origin.host == '10.0.2.2'));
  final catalogue = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(
          ApiClient.production(store, host: Env.host, authorize: false),
          BookCache(File('${directory.path}/catalogue.json')),
        );
  final shelf = Env.useFakes
      ? FakeShelfRepository()
      : HttpShelfRepository(
          ApiClient.production(store, host: allowShelf ? origin.host : ''),
          allowShelf ? origin : null,
        );
  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          AccountModel(account, signedIn: signedIn, settings: settings),
      child: ShelfmarkApp(catalogue: catalogue, shelf: shelf),
    ),
  );
}

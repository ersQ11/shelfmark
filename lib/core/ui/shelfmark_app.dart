import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/account_model.dart';
import '../../features/account/login_screen.dart';
import '../../features/catalogue/catalogue_model.dart';
import '../../features/catalogue/catalogue_repository.dart';
import '../../features/shelf/shelf_model.dart';
import '../../features/shelf/shelf_repository.dart';
import 'routes.dart';
import 'shelfmark_home.dart';

class ShelfmarkApp extends StatelessWidget {
  const ShelfmarkApp({super.key, required this.catalogue, required this.shelf});
  final CatalogueRepository catalogue;
  final ShelfRepository shelf;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountModel>();
    final signedIn = account.signedIn;
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Shelfmark',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: account.settings.dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: signedIn ? Routes.home : Routes.login,
      routes: {
        if (signedIn)
          Routes.home: (_) => const ShelfmarkHome()
        else
          Routes.login: (_) => const LoginScreen(),
      },
    );
    if (!signedIn) return app;
    Future<void> expire() => account.signOut(expired: true);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(catalogue, expire),
        ),
        ChangeNotifierProvider(create: (_) => ShelfModel(shelf, expire)),
      ],
      child: app,
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    splashFactory: InkRipple.splashFactory,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff136057),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}

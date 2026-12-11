import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shelfmark/core/env.dart';
import 'package:shelfmark/core/api/api_exception.dart';
import 'package:shelfmark/core/ui/shelfmark_app.dart';
import 'package:shelfmark/features/account/account_model.dart';
import 'package:shelfmark/features/account/fake_account_repository.dart';
import 'package:shelfmark/features/catalogue/fake_catalogue_repository.dart';
import 'package:shelfmark/features/shelf/fake_shelf_repository.dart';
import 'package:shelfmark/features/shelf/reading_status.dart';
import 'package:shelfmark/features/shelf/shelf_entry.dart';

class _DelayedShelfRepository extends FakeShelfRepository {
  final saving = Completer<void>();
  int createCalls = 0;

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    createCalls++;
    await saving.future;
    return super.create(entry);
  }
}

void main() {
  Widget app({
    bool signedIn = true,
    FakeCatalogueRepository? catalogue,
    FakeShelfRepository? shelf,
  }) {
    final repo = FakeAccountRepository(signedIn: signedIn);
    return ChangeNotifierProvider(
      create: (_) =>
          AccountModel(repo, signedIn: signedIn, settings: repo.readSettings()),
      child: ShelfmarkApp(
        catalogue: catalogue ?? FakeCatalogueRepository(),
        shelf: shelf ?? FakeShelfRepository(),
      ),
    );
  }

  testWidgets('auth gate opens with a session and sign out returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Pride and Prejudice'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets(
    'sign-in validation and a successful submission unlock the catalogue',
    (tester) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'reader@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'shelfmark');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Browse books'), findsOneWidget);
    },
  );

  testWidgets('catalogue shows 503 with working retry', (tester) async {
    await tester.pumpWidget(
      app(
        catalogue: FakeCatalogueRepository()
          ..nextError = const ServerException(503),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Pride and Prejudice'), findsOneWidget);
  });

  testWidgets('shelf shows offline retry and then a useful empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        shelf: FakeShelfRepository()..nextError = const NoConnectionException(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shelf'));
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Browse catalogue'), findsOneWidget);
    await tester.tap(find.text('Browse catalogue'));
    await tester.pumpAndSettle();
    expect(find.text('Browse books'), findsOneWidget);
  });

  testWidgets(
    'book detail opens the form, validates, saves and appears on shelf',
    (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pride and Prejudice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to shelf'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save book'));
      await tester.tap(find.text('Save book'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a target date'), findsOneWidget);
      await tester.ensureVisible(find.text('Target date'));
      await tester.tap(find.byType(TextFormField).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save book'));
      await tester.tap(find.text('Save book'));
      await tester.pumpAndSettle();
      expect(find.text('Added to your shelf'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shelf'));
      await tester.pumpAndSettle();
      expect(find.text('Pride and Prejudice'), findsOneWidget);

      await tester.tap(find.text('Pride and Prejudice'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), '37');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save book'));
      await tester.tap(find.text('Save book'));
      await tester.pumpAndSettle();
      expect(find.textContaining('37 pages'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.textContaining('37 pages'), findsOneWidget);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Browse catalogue'), findsOneWidget);
    },
  );

  testWidgets('HTTP 401 closes in-app navigation and opens login', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        catalogue: FakeCatalogueRepository()
          ..nextError = const UnauthorizedException(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Save is disabled in flight and double tap creates one entry', (
    tester,
  ) async {
    final shelf = _DelayedShelfRepository();
    await tester.pumpWidget(app(shelf: shelf));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pride and Prejudice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to shelf'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Target date'));
    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final save = find.text('Save book');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save);
    await tester.pump();

    final savingButton = find.ancestor(
      of: find.byType(CircularProgressIndicator),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(savingButton).onPressed, isNull);
    expect(shelf.createCalls, 1);
    shelf.saving.complete();
    await tester.pumpAndSettle();
    expect(await shelf.getAll(), hasLength(1));
  });

  testWidgets('shelf keeps a readable single column with large text', (
    tester,
  ) async {
    final shelf = FakeShelfRepository();
    for (final title in ['First book', 'Second book']) {
      await shelf.create(
        ShelfEntry(
          id: '',
          bookKey: title,
          bookTitle: title,
          status: ReadingStatus.reading,
          pagesRead: 0,
          targetDate: DateTime(2027),
          note: null,
        ),
      );
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(590, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(shelf: shelf));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shelf'));
    await tester.pumpAndSettle();
    final first = find.text('First book');
    final second = find.text('Second book');
    expect(tester.getCenter(first).dx, tester.getCenter(second).dx);
    tester.view.physicalSize = const Size(610, 800);
    await tester.pumpAndSettle();
    expect(tester.getCenter(first).dx, tester.getCenter(second).dx);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shelf form stays scrollable with the keyboard open', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pride and Prejudice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to shelf'));
    await tester.pumpAndSettle();

    final pages = find.byType(TextFormField).first;
    await tester.enterText(pages, '-1');
    await tester.pump();
    expect(find.text('Enter a whole number of zero or more'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    final save = find.text('Save book');
    final formScroll = find
        .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(save, 100, scrollable: formScroll);
    expect(save.hitTestable(), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Add to shelf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('catalogue adapts at 600 logical pixels and accepts large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(590, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final books = find.byType(Card);
    expect(tester.getCenter(books.at(0)).dx, tester.getCenter(books.at(1)).dx);
    tester.view.physicalSize = const Size(610, 800);
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(books.at(0)).dx,
      lessThan(tester.getCenter(books.at(1)).dx),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'settings change the theme and About shows version and environment',
    (tester) async {
      PackageInfo.setMockInitialValues(
        appName: 'Shelfmark',
        packageName: 'kz.adil.shelfmark',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark mode'));
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Dark mode'));
      expect(Theme.of(context).brightness, Brightness.dark);
      await tester.ensureVisible(find.text('About'));
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('1.0.0 (1)'), findsOneWidget);
      expect(find.text(Env.host), findsOneWidget);
    },
  );
}

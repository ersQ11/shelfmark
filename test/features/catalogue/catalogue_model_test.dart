import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelfmark/core/api/api_client.dart';
import 'package:shelfmark/core/api/api_exception.dart';
import 'package:shelfmark/core/storage/secure_store.dart';
import 'package:shelfmark/features/catalogue/book.dart';
import 'package:shelfmark/features/catalogue/book_cache.dart';
import 'package:shelfmark/features/catalogue/book_page.dart';
import 'package:shelfmark/features/catalogue/catalogue_model.dart';
import 'package:shelfmark/features/catalogue/catalogue_repository.dart';
import 'package:shelfmark/features/catalogue/fake_catalogue_repository.dart';
import 'package:shelfmark/features/catalogue/http_catalogue_repository.dart';

class DelayedCatalogue implements CatalogueRepository {
  final completion = Completer<BookPage>();
  @override
  Future<BookPage> search(String query, {required int page}) =>
      completion.future;
}

void main() {
  test('book takes an immutable snapshot of caller-provided authors', () {
    final authors = ['Jane Austen'];
    final book = Book(key: '/works/OL1W', title: 'Emma', authors: authors);

    authors.add('Another author');
    expect(book.authors, ['Jane Austen']);
    expect(() => book.authors.add('Another author'), throwsUnsupportedError);
  });

  test('book and nested edition round trip', () {
    final source = FakeCatalogueRepository.books.first;
    final book = Book.fromJson(source.toJson());
    expect(book.byline, 'Jane Austen');
    expect(book.edition?.key, source.edition?.key);
    expect(book.toJson().toString(), source.toJson().toString());
  });

  test('bad catalogue field says what failed', () {
    expect(
      () => Book.fromJson({'key': 'OL1W', 'title': 42}),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'field',
          'title',
        ),
      ),
    );
  });

  test('pagination grows and replaces the old query', () async {
    final model = CatalogueModel(FakeCatalogueRepository(), () async {});
    await model.search('Jane Austen');
    expect(model.books, hasLength(2));
    await model.next();
    expect(model.books, hasLength(3));
    expect(model.hasMore, isFalse);
    await model.search('Hobbit');
    expect(model.books.single.title, 'The Hobbit');
    model.dispose();
  });

  test('catalogue represents offline and retries', () async {
    final repository = FakeCatalogueRepository()
      ..nextError = const NoConnectionException();
    final model = CatalogueModel(repository, () async {});
    await model.search('Jane Austen');
    expect(model.error, isA<NoConnectionException>());
    await model.search('Jane Austen');
    expect(model.books, isNotEmpty);
    model.dispose();
  });

  test('leaving a screen during a load ignores the completion', () async {
    final repository = DelayedCatalogue();
    final model = CatalogueModel(repository, () async {});
    final search = model.search('Tolkien');
    model.dispose();
    repository.completion.complete(const BookPage([], hasMore: false));
    await search;
    expect(model.books, isEmpty);
  });

  test(
    'real repository sends paging parameters and reads matching cache offline',
    () async {
      final dir = await Directory.systemTemp.createTemp('shelfmark-test');
      addTearDown(() => dir.delete(recursive: true));
      var offline = false;
      final api = ApiClient(
        MockClient((request) async {
          expect(
            request.url.queryParameters,
            containsPair('q', offline ? 'Tolkien' : 'Austen'),
          );
          expect(request.url.queryParameters, containsPair('page', '1'));
          if (offline) throw const SocketException('offline');
          return http.Response(
            '{"docs":[{"key":"OL1W","title":"Emma","editions":{"docs":[{"key":"/books/OL1M","title":"Emma"}]}}],"numFound":20}',
            200,
          );
        }),
        const SecureStore(),
        authorize: false,
      );
      final repo = HttpCatalogueRepository(
        api,
        BookCache(File('${dir.path}/books.json')),
      );
      final live = await repo.search('Austen', page: 1);
      expect(live.hasMore, isTrue);
      expect(live.books.single.edition?.title, 'Emma');
      offline = true;
      final cached = await repo.search('Tolkien', page: 1);
      expect(cached.savedQuery, 'Austen');
      expect(cached.savedAt, isNotNull);
      expect(cached.books.single.title, 'Emma');
    },
  );
}

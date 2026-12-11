import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelfmark/core/api/api_client.dart';
import 'package:shelfmark/core/api/api_exception.dart';
import 'package:shelfmark/core/storage/secure_store.dart';
import 'package:shelfmark/features/catalogue/fake_catalogue_repository.dart';
import 'package:shelfmark/features/shelf/fake_shelf_repository.dart';
import 'package:shelfmark/features/shelf/http_shelf_repository.dart';
import 'package:shelfmark/features/shelf/reading_status.dart';
import 'package:shelfmark/features/shelf/shelf_entry.dart';
import 'package:shelfmark/features/shelf/shelf_model.dart';

ShelfEntry sample() => ShelfEntry(
  id: '',
  bookKey: '/works/OL82563W',
  bookTitle: 'Saved title',
  status: ReadingStatus.reading,
  pagesRead: 42,
  targetDate: DateTime(2026, 12, 29),
  note: null,
);

class TestShelfStore extends SecureStore {
  const TestShelfStore();
  @override
  Future<String?> readToken() async => 'test-session';
}

void main() {
  test('shelf model round trips nullable note and date', () {
    final entry = sample();
    expect(ShelfEntry.fromJson(entry.toJson()).toJson(), entry.toJson());
    expect(ShelfEntry.fromJson({...entry.toJson(), 'id': 12}).id, '12');
  });

  test('invalid shelf field has a specific parsing error', () {
    expect(
      () => ShelfEntry.fromJson({...sample().toJson(), 'pagesRead': '42'}),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'field',
          'pagesRead',
        ),
      ),
    );
  });

  test('join displays catalogue title with a stable fallback', () {
    final entry = sample();
    final book = FakeCatalogueRepository.books.first;
    expect(entry.titleFrom({}), 'Saved title');
    expect(entry.titleFrom({book.key: book}), book.title);
  });

  test('create, filter, edit and delete use the repository result', () async {
    final repository = FakeShelfRepository();
    final model = ShelfModel(repository, () async {});
    final saved = await model.save(sample());
    expect(saved?.id, '1');
    expect(model.forStatus(ReadingStatus.reading), hasLength(1));
    final updated = await model.save(
      sample().copyWith(id: '1', status: ReadingStatus.finished),
    );
    expect(updated?.status, ReadingStatus.finished);
    expect(model.forStatus(ReadingStatus.reading), isEmpty);
    expect(await model.remove('1'), isTrue);
    expect(model.count, 0);
    model.dispose();
  });

  test('shelf exposes its last offline error until retry succeeds', () async {
    final repository = FakeShelfRepository()
      ..nextError = const NoConnectionException();
    final model = ShelfModel(repository, () async {});
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    await model.load();
    expect(model.error, isNull);
    model.dispose();
  });

  test('shelf expiration is forwarded to the auth gate', () async {
    final repository = FakeShelfRepository()
      ..nextError = const UnauthorizedException();
    var expired = false;
    final model = ShelfModel(repository, () async => expired = true);
    await model.load();
    expect(expired, isTrue);
    model.dispose();
  });

  test('HTTP CRUD uses correct verbs, paths, body and status codes', () async {
    final methods = <String>[];
    final api = ApiClient(
      MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-session');
        methods.add('${request.method} ${request.url.path}');
        final result = sample().copyWith(id: '1').toJson();
        if (request.method == 'POST' || request.method == 'PUT') {
          expect(request.headers['Content-Type'], contains('application/json'));
          expect(jsonDecode(request.body), isNot(contains('id')));
          return http.Response(
            jsonEncode(result),
            request.method == 'POST' ? 201 : 200,
          );
        }
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(
          jsonEncode(request.url.path.endsWith('/1') ? result : [result]),
          200,
        );
      }),
      const TestShelfStore(),
    );
    final shelf = HttpShelfRepository(api, Uri.https('example.com', '/api'));
    await shelf.getAll();
    await shelf.getById('1');
    await shelf.create(sample());
    await shelf.update(sample().copyWith(id: '1'));
    await shelf.delete('1');
    expect(methods, [
      'GET /api/shelf',
      'GET /api/shelf/1',
      'POST /api/shelf',
      'PUT /api/shelf/1',
      'DELETE /api/shelf/1',
    ]);
  });

  test(
    'unconfigured shelf reports a configuration error without network traffic',
    () async {
      final client = ApiClient(
        MockClient((_) async {
          fail('No request should be sent without an endpoint');
        }),
        const TestShelfStore(),
      );
      final shelf = HttpShelfRepository(client, null);
      await expectLater(
        shelf.getAll(),
        throwsA(isA<MissingShelfOriginException>()),
      );
    },
  );
}

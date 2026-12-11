import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelfmark/core/api/api_client.dart';
import 'package:shelfmark/core/api/api_exception.dart';
import 'package:shelfmark/core/storage/secure_store.dart';

class TestStore extends SecureStore {
  const TestStore();
  @override
  Future<String?> readToken() async => 'demo-token';
}

void main() {
  final uri = Uri.https('example.com', '/sample');

  for (final MapEntry(:key, :value) in {
    401: isA<UnauthorizedException>(),
    404: isA<NotFoundException>(),
    429: isA<ClientStatusException>().having((e) => e.status, 'status', 429),
    503: isA<ServerException>().having((e) => e.status, 'status', 503),
  }.entries) {
    test('HTTP $key is a specific exception', () async {
      final client = ApiClient(
        MockClient((_) async => http.Response('{}', key)),
        const TestStore(),
      );
      final response = await client.get(uri);
      expect(
        () => client.decodeResponse(response, expectedStatus: 200),
        throwsA(value),
      );
    });
  }

  test('maps a network socket error', () async {
    final client = ApiClient(
      MockClient((_) async => throw const SocketException('offline')),
      const TestStore(),
    );
    await expectLater(client.get(uri), throwsA(isA<NoConnectionException>()));
  });

  test('rejects malformed JSON', () async {
    final client = ApiClient(
      MockClient((_) async => http.Response('{', 200)),
      const TestStore(),
    );
    final response = await client.get(uri);
    expect(
      () => client.decodeResponse(response, expectedStatus: 200),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('a public-catalogue request carries no bearer value', () async {
    final client = ApiClient(
      MockClient((request) async {
        expect(request.headers['Authorization'], isNull);
        return http.Response('{}', 200);
      }),
      const TestStore(),
      authorize: false,
    );
    await client.get(uri);
  });
}

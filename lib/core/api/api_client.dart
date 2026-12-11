import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._store, {
    this.host = Env.host,
    this.authorize = true,
  });

  factory ApiClient.production(
    SecureStore store, {
    required String host,
    bool authorize = true,
  }) => ApiClient(http.Client(), store, host: host, authorize: authorize);

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final bool authorize;

  Future<Map<String, String>> _headers() async {
    try {
      return {
        'Accept': 'application/json',
        if (authorize)
          if (await _store.readToken() case final token?)
            'Authorization': 'Bearer $token',
      };
    } on PlatformException {
      throw const UnauthorizedException();
    }
  }

  Future<http.Response> get(Uri uri) => _send('GET', uri);

  Future<http.Response> post(Uri uri, {required String body}) =>
      _send('POST', uri, body: body);

  Future<http.Response> put(Uri uri, {required String body}) =>
      _send('PUT', uri, body: body);

  Future<http.Response> delete(Uri uri) => _send('DELETE', uri);

  Future<http.Response> _send(String method, Uri uri, {String? body}) async {
    final watch = Stopwatch()..start();
    int? status;
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      method,
      uri,
      abortTrigger: abort.future,
    );
    try {
      request.headers.addAll(await _headers());
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = body;
      }
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              abort.complete();
              throw TimeoutException('$method ${uri.path}');
            },
          );
      status = response.statusCode;
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (kDebugMode) {
        log(
          '$method ${uri.path} → ${status ?? 'no HTTP status'} (${watch.elapsedMilliseconds} ms)',
          name: 'api',
        );
      }
    }
  }

  void _check(http.Response response) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw ClientStatusException(status);
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  Object? decodeResponse(
    http.Response response, {
    required int expectedStatus,
  }) {
    _check(response);
    if (response.statusCode != expectedStatus) {
      throw BadResponseException(
        'Expected HTTP $expectedStatus, got ${response.statusCode}',
      );
    }
    return _decode(response);
  }

  void checkDelete(http.Response response) {
    _check(response);
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw BadResponseException('Delete HTTP ${response.statusCode}');
    }
  }

  void close() => _client.close();
}

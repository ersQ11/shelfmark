import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class HttpShelfRepository implements ShelfRepository {
  const HttpShelfRepository(this.api, this.origin);

  final ApiClient api;
  final Uri? origin;

  Uri _uri([String? id]) {
    final base = origin;
    if (base == null) throw const MissingShelfOriginException();
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((part) => part.isNotEmpty),
        'shelf',
        ?id,
      ],
    );
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    final json = api.decodeResponse(await api.get(_uri()), expectedStatus: 200);
    if (json is! List) {
      if (kDebugMode) log('Shelf field: expected a list', name: 'api');
      throw const BadResponseException('Shelf: expected a list');
    }
    return List.unmodifiable(json.map(_entry));
  }

  @override
  Future<ShelfEntry> getById(String id) async =>
      _entry(api.decodeResponse(await api.get(_uri(id)), expectedStatus: 200));

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    final json = entry.toJson()..remove('id');
    final response = await api.post(_uri(), body: jsonEncode(json));
    return _entry(api.decodeResponse(response, expectedStatus: 201));
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final json = entry.toJson()..remove('id');
    final response = await api.put(_uri(entry.id), body: jsonEncode(json));
    return _entry(api.decodeResponse(response, expectedStatus: 200));
  }

  @override
  Future<void> delete(String id) async =>
      api.checkDelete(await api.delete(_uri(id)));

  ShelfEntry _entry(Object? json) {
    try {
      if (json is! Map<String, Object?>) throw const FormatException('entry');
      return ShelfEntry.fromJson(json);
    } on FormatException catch (error) {
      if (kDebugMode) log('Shelf field: ${error.message}', name: 'api');
      throw BadResponseException('Shelf: ${error.message}');
    }
  }
}

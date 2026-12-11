import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_cache.dart';
import 'book_page.dart';
import 'catalogue_repository.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this.api, this.cache);

  final ApiClient api;
  final BookCache cache;
  static const limit = 12;
  int _latestFirstPage = 0;

  @override
  Future<BookPage> search(String query, {required int page}) async {
    final firstPage = page == 1 ? ++_latestFirstPage : null;
    try {
      final response = await api.get(
        Uri.https(api.host, '/search.json', {
          'q': query,
          'page': '$page',
          'limit': '$limit',
          'fields': 'key,title,author_name,first_publish_year,editions,editions.key,editions.title',
        }),
      );
      final json = api.decodeResponse(response, expectedStatus: 200);
      if (json case {
        'docs': final List<Object?> docs,
        'numFound': final num total,
      }) {
        final books = docs.map((row) {
          if (row is! Map<String, Object?>) {
            throw const FormatException('docs[]');
          }
          return Book.fromJson(row);
        });
        final result = BookPage(
          List.unmodifiable(books),
          hasMore: page * limit < total,
        );
        if (firstPage == _latestFirstPage) await cache.write(query, result);
        return result;
      }
      throw const FormatException('docs or numFound');
    } on NoConnectionException {
      final saved = page == 1 ? await cache.read() : null;
      if (saved != null) return saved;
      rethrow;
    } on FormatException catch (error) {
      if (kDebugMode) {
        log('Open Library search field: ${error.message}', name: 'api');
      }
      throw BadResponseException('Open Library search: ${error.message}');
    }
  }
}

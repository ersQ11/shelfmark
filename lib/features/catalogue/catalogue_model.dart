import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'catalogue_repository.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this.repository, this.onUnauthorized);

  final CatalogueRepository repository;
  final Future<void> Function() onUnauthorized;
  static const defaultQuery = 'Jane Austen';

  String query = defaultQuery;
  List<Book> books = const [];
  bool loading = false;
  bool hasMore = false;
  DateTime? savedAt;
  String? savedQuery;
  ApiException? error;
  ApiException? pageError;
  int _page = 1;
  bool _disposed = false;
  Timer? _debounce;

  void type(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(search(value)),
    );
  }

  Future<void> search(String value) async {
    _debounce?.cancel();
    if (_disposed) return;
    final requestedQuery = value.trim().isEmpty ? defaultQuery : value.trim();
    if (loading && query == requestedQuery && _requestedPage == 1) return;
    query = requestedQuery;
    await _load(1);
  }

  int _requestId = 0;
  int _requestedPage = 1;

  Future<void> next() async {
    if (_disposed || loading || !hasMore) return;
    await _load(_page + 1);
  }

  Future<void> _load(int page) async {
    final request = ++_requestId;
    _requestedPage = page;
    final requestedQuery = query;
    loading = true;
    pageError = null;
    if (page == 1) {
      books = const [];
      savedAt = null;
      savedQuery = null;
      error = null;
      hasMore = false;
    }
    notifyListeners();
    try {
      final result = await repository.search(requestedQuery, page: page);
      if (_disposed || request != _requestId) return;
      final unique = {
        for (final book in [...books, ...result.books]) book.key: book,
      };
      books = List.unmodifiable(unique.values);
      _page = page;
      hasMore = result.hasMore;
      savedAt = result.savedAt;
      savedQuery = result.savedQuery;
    } on ApiException catch (failure) {
      if (_disposed || request != _requestId) return;
      if (page == 1) {
        error = failure;
      } else {
        pageError = failure;
      }
      if (failure is UnauthorizedException) await onUnauthorized();
    } finally {
      if (!_disposed && request == _requestId) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}

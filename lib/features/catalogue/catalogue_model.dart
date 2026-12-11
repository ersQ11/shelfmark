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
  DateTime? savedAt;
  String? savedQuery;
  ApiException? error;
  bool _disposed = false;
  Future<void> search(String value) async {
    if (_disposed) return;
    final requestedQuery = value.trim().isEmpty ? defaultQuery : value.trim();
    if (loading && query == requestedQuery) return;
    query = requestedQuery;
    await _load();
  }

  int _requestId = 0;

  Future<void> _load() async {
    final request = ++_requestId;
    final requestedQuery = query;
    loading = true;
    books = const [];
    savedAt = null;
    savedQuery = null;
    error = null;
    notifyListeners();
    try {
      final result = await repository.search(requestedQuery, page: 1);
      if (_disposed || request != _requestId) return;
      books = List.unmodifiable(result.books);
      savedAt = result.savedAt;
      savedQuery = result.savedQuery;
    } on ApiException catch (failure) {
      if (_disposed || request != _requestId) return;
      error = failure;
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
    super.dispose();
  }
}

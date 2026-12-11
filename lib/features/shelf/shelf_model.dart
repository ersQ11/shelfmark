import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/book.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  ShelfModel(this.repository, this.onUnauthorized);

  final ShelfRepository repository;
  final Future<void> Function() onUnauthorized;

  List<ShelfEntry> entries = const [];
  final Map<String, Book> _catalogue = {};
  bool loading = false;
  bool saving = false;
  ApiException? error;
  bool _disposed = false;

  int get count => entries.length;

  List<ShelfEntry> forStatus(ReadingStatus? status) => status == null
      ? entries
      : entries.where((entry) => entry.status == status).toList();

  void rememberBooks(List<Book> books) {
    for (final book in books) {
      _catalogue[book.key] = book;
    }
  }

  String titleFor(ShelfEntry entry) => entry.titleFrom(_catalogue);

  Future<void> load() async {
    if (loading || saving || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.getAll();
      if (!_disposed) entries = result;
    } on ApiException catch (failure) {
      if (_disposed) return;
      error = failure;
      if (failure is UnauthorizedException) await onUnauthorized();
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<ShelfEntry?> save(ShelfEntry entry) => _mutate(() async {
    final saved = entry.id.isEmpty
        ? await repository.create(entry)
        : await repository.update(entry);
    entries = List.unmodifiable([
      for (final existing in entries)
        if (existing.id == saved.id) saved else existing,
      if (!entries.any((existing) => existing.id == saved.id)) saved,
    ]);
    return saved;
  });

  Future<bool?> remove(String id) => _mutate(() async {
    await repository.delete(id);
    entries = List.unmodifiable(entries.where((entry) => entry.id != id));
    return true;
  });

  Future<T?> _mutate<T>(Future<T> Function() task) async {
    if (saving || loading || _disposed) return null;
    saving = true;
    notifyListeners();
    try {
      return await task();
    } on ApiException catch (error) {
      if (!_disposed && error is UnauthorizedException) await onUnauthorized();
      rethrow;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class FakeShelfRepository implements ShelfRepository {
  ApiException? nextError;
  int _nextId = 1;
  final Map<String, ShelfEntry> _entries = {};

  void _check() {
    final failure = nextError;
    nextError = null;
    if (failure != null) throw failure;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    _check();
    return List.unmodifiable(_entries.values);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    _check();
    return _entries[id] ?? (throw const NotFoundException());
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    _check();
    final saved = entry.copyWith(id: '${_nextId++}');
    _entries[saved.id] = saved;
    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await getById(entry.id);
    _entries[entry.id] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _entries.remove(id);
  }
}

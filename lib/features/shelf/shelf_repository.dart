import 'shelf_entry.dart';

abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);
  Future<ShelfEntry> create(ShelfEntry entry);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}

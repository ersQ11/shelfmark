import 'book_page.dart';

abstract interface class CatalogueRepository {
  Future<BookPage> search(String query, {required int page});
}

import 'book.dart';

class BookPage {
  const BookPage(
    this.books, {
    required this.hasMore,
    this.savedAt,
    this.savedQuery,
  });
  final List<Book> books;
  final bool hasMore;
  final DateTime? savedAt;
  final String? savedQuery;
}

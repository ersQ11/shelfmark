import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_edition.dart';
import 'book_page.dart';
import 'catalogue_repository.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  static final books = List<Book>.unmodifiable([
    Book(
      key: '/works/OL82563W',
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      year: 1813,
      edition: const BookEdition(
        key: '/books/OL7353617M',
        title: 'Pride and Prejudice',
      ),
    ),
    Book(
      key: '/works/OL1097786W',
      title: 'Emma',
      authors: ['Jane Austen'],
      year: 1815,
    ),
    Book(
      key: '/works/OL17005W',
      title: 'Persuasion',
      authors: ['Jane Austen'],
      year: 1817,
    ),
    Book(
      key: '/works/OL18529W',
      title: 'The Hobbit',
      authors: ['J. R. R. Tolkien'],
      year: 1937,
    ),
  ]);

  ApiException? nextError;

  @override
  Future<BookPage> search(String query, {required int page}) async {
    final failure = nextError;
    nextError = null;
    if (failure != null) throw failure;
    final term = query.toLowerCase();
    final matches = books
        .where(
          (book) => '${book.title} ${book.byline}'.toLowerCase().contains(term),
        )
        .toList();
    const pageSize = 2;
    return BookPage(
      List.unmodifiable(matches.skip((page - 1) * pageSize).take(pageSize)),
      hasMore: page * pageSize < matches.length,
    );
  }
}

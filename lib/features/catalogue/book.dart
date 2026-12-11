import 'book_edition.dart';

class Book {
  Book({
    required this.key,
    required this.title,
    List<String> authors = const [],
    this.year,
    this.edition,
  }) : authors = List.unmodifiable(authors);

  final String key;
  final String title;
  final List<String> authors;
  final int? year;
  final BookEdition? edition;

  String get byline => authors.isEmpty ? 'Unknown author' : authors.join(', ');

  factory Book.fromJson(Map<String, Object?> json) {
    final key = json['key'];
    final title = json['title'];
    final authors = json['author_name'];
    final year = json['first_publish_year'];
    final editions = json['editions'];
    if (key is! String || !RegExp(r'^(?:/works/)?OL[0-9]+W$').hasMatch(key)) {
      throw const FormatException('key');
    }
    if (title is! String) throw const FormatException('title');
    if (authors != null &&
        (authors is! List || authors.any((a) => a is! String))) {
      throw const FormatException('author_name');
    }
    if (year != null && year is! num) {
      throw const FormatException('first_publish_year');
    }
    final rawEdition = switch (editions) {
      {'docs': [final Map<String, Object?> first, ...]} => BookEdition.fromJson(
        first,
      ),
      null || {'docs': []} => null,
      _ => throw const FormatException('editions.docs'),
    };
    return Book(
      key: key.startsWith('/') ? key : '/works/$key',
      title: title,
      authors: (authors as List?)?.cast<String>() ?? const <String>[],
      year: (year as num?)?.toInt(),
      edition: rawEdition,
    );
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'title': title,
    'author_name': authors,
    'first_publish_year': year,
    if (edition case final value?)
      'editions': {
        'docs': [value.toJson()],
      },
  };

  Book copyWith({String? title}) => Book(
    key: key,
    title: title ?? this.title,
    authors: authors,
    year: year,
    edition: edition,
  );
}

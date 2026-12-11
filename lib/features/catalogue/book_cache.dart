import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'book.dart';
import 'book_page.dart';

class BookCache {
  BookCache(this.file);

  final File file;

  Future<void> _writes = Future<void>.value();

  Future<void> write(String query, BookPage page) =>
      _writes = _writes.then((_) => _write(query, page));

  Future<void> _write(String query, BookPage page) async {
    try {
      final pending = File('${file.path}.pending');
      await pending.writeAsString(
        jsonEncode({
          'query': query,
          'savedAt': DateTime.now().toUtc().toIso8601String(),
          'books': page.books.map((book) => book.toJson()).toList(),
        }),
        flush: true,
      );
      await pending.rename(file.path);
    } on FileSystemException catch (error) {
      if (kDebugMode) {
        log('Could not save catalogue cache', name: 'catalogue', error: error);
      }
    }
  }

  Future<BookPage?> read() async {
    try {
      final json = jsonDecode(await file.readAsString());
      if (json case {
        'query': final String savedQuery,
        'savedAt': final String time,
        'books': final List<Object?> books,
      }) {
        return BookPage(
          List.unmodifiable(
            books.map((book) => Book.fromJson(book as Map<String, Object?>)),
          ),
          hasMore: false,
          savedAt: DateTime.parse(time),
          savedQuery: savedQuery,
        );
      }
      return null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

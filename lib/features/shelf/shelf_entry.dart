import '../catalogue/book.dart';
import 'reading_status.dart';

class ShelfEntry {
  const ShelfEntry({
    required this.id,
    required this.bookKey,
    required this.bookTitle,
    required this.status,
    required this.pagesRead,
    required this.targetDate,
    required this.note,
  });

  final String id;
  final String bookKey;
  final String bookTitle;
  final ReadingStatus status;
  final int pagesRead;
  final DateTime targetDate;
  final String? note;

  String titleFrom(Map<String, Book> catalogue) =>
      catalogue[bookKey]?.title ?? bookTitle;

  factory ShelfEntry.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final key = json['bookKey'];
    final title = json['bookTitle'];
    final status = json['status'];
    final pages = json['pagesRead'];
    final date = json['targetDate'];
    final note = json['note'];
    if (id is! String && id is! int) throw const FormatException('id');
    if (key is! String) throw const FormatException('bookKey');
    if (title is! String) throw const FormatException('bookTitle');
    if (pages is! num ||
        !pages.isFinite ||
        pages < 0 ||
        pages != pages.round()) {
      throw const FormatException('pagesRead');
    }
    if (date is! String || DateTime.tryParse(date) == null) {
      throw const FormatException('targetDate');
    }
    if (note != null && note is! String) throw const FormatException('note');
    final statusValue = ReadingStatus.values.asNameMap()[status];
    if (statusValue == null) throw const FormatException('status');
    return ShelfEntry(
      id: id.toString(),
      bookKey: key,
      bookTitle: title,
      status: statusValue,
      pagesRead: pages.toInt(),
      targetDate: DateTime.parse(date),
      note: note as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'bookKey': bookKey,
    'bookTitle': bookTitle,
    'status': status.name,
    'pagesRead': pagesRead,
    'targetDate': targetDate.toIso8601String(),
    'note': note,
  };

  ShelfEntry copyWith({
    String? id,
    ReadingStatus? status,
    int? pagesRead,
    DateTime? targetDate,
    String? Function()? note,
  }) => ShelfEntry(
    id: id ?? this.id,
    bookKey: bookKey,
    bookTitle: bookTitle,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    targetDate: targetDate ?? this.targetDate,
    note: note == null ? this.note : note(),
  );
}

class BookEdition {
  const BookEdition({required this.title, required this.key});
  final String title;
  final String key;

  factory BookEdition.fromJson(Map<String, Object?> json) => switch (json) {
    {'title': final String title, 'key': final String key} => BookEdition(
      title: title,
      key: key,
    ),
    _ => throw const FormatException('editions.docs[].title or key'),
  };

  Map<String, Object?> toJson() => {'title': title, 'key': key};

  BookEdition copyWith({String? title, String? key}) =>
      BookEdition(title: title ?? this.title, key: key ?? this.key);
}

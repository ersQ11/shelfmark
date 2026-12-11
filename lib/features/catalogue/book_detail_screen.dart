import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';
import '../../core/ui/routes.dart';
import '../shelf/shelf_entry.dart';
import '../shelf/shelf_form_screen.dart';
import 'book.dart';

part 'book_detail_screen_state.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});
  final Book book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

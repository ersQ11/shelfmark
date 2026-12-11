import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/request_view.dart';
import '../catalogue/book.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

part 'shelf_form_screen_state.dart';

class ShelfFormScreen extends StatefulWidget {
  const ShelfFormScreen({super.key, this.entry, this.book})
    : assert(entry != null || book != null);

  final ShelfEntry? entry;
  final Book? book;

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/request_view.dart';
import '../../core/ui/routes.dart';
import '../account/account_model.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_form_screen.dart';
import 'shelf_model.dart';

part 'shelf_screen_state.dart';

class ShelfScreen extends StatefulWidget {
  const ShelfScreen({super.key, required this.openCatalogue});
  final VoidCallback openCatalogue;

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

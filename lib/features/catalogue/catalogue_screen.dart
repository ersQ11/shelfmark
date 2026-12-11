import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/request_view.dart';
import '../../core/ui/routes.dart';
import 'book.dart';
import 'book_detail_screen.dart';
import 'catalogue_model.dart';

part 'catalogue_screen_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

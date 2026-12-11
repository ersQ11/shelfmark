import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/settings_screen.dart';
import '../../features/catalogue/catalogue_model.dart';
import '../../features/catalogue/catalogue_screen.dart';
import '../../features/shelf/shelf_model.dart';
import '../../features/shelf/shelf_screen.dart';

part 'shelfmark_home_state.dart';

class ShelfmarkHome extends StatefulWidget {
  const ShelfmarkHome({super.key});

  @override
  State<ShelfmarkHome> createState() => _ShelfmarkHomeState();
}

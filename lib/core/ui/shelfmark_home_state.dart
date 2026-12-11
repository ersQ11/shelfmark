part of 'shelfmark_home.dart';

class _ShelfmarkHomeState extends State<ShelfmarkHome> {
  int _tab = 0;
  bool _shelfRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<CatalogueModel>().search(CatalogueModel.defaultQuery),
      );
    });
  }

  void _select(int tab) {
    if (tab == 1) {
      final shelf = context.read<ShelfModel>();
      shelf.rememberBooks(context.read<CatalogueModel>().books);
      if (!_shelfRequested) {
        _shelfRequested = true;
        unawaited(shelf.load());
      }
    }
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    // Only rebuild the navigation badge when the number of shelf entries changes.
    final count = context.select((ShelfModel model) => model.count);
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final pages = IndexedStack(
      index: _tab,
      children: [
        const CatalogueScreen(),
        ShelfScreen(openCatalogue: () => _select(0)),
        const SettingsScreen(),
      ],
    );
    final shelfIcon = Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.bookmarks_outlined),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(['Browse books', 'My shelf', 'Settings'][_tab]),
      ),
      body: SafeArea(
        child: isWide
            ? Row(
                children: [
                  _rail(shelfIcon),
                  Expanded(child: pages),
                ],
              )
            : pages,
      ),
      bottomNavigationBar: isWide ? null : _bar(shelfIcon),
    );
  }

  NavigationRail _rail(Widget shelfIcon) => NavigationRail(
    selectedIndex: _tab,
    labelType: NavigationRailLabelType.all,
    onDestinationSelected: _select,
    destinations: [
      const NavigationRailDestination(
        icon: Icon(Icons.search),
        label: Text('Browse'),
      ),
      NavigationRailDestination(icon: shelfIcon, label: const Text('Shelf')),
      const NavigationRailDestination(
        icon: Icon(Icons.settings_outlined),
        label: Text('Settings'),
      ),
    ],
  );

  NavigationBar _bar(Widget shelfIcon) => NavigationBar(
    selectedIndex: _tab,
    onDestinationSelected: _select,
    destinations: [
      const NavigationDestination(icon: Icon(Icons.search), label: 'Browse'),
      NavigationDestination(icon: shelfIcon, label: 'Shelf'),
      const NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        label: 'Settings',
      ),
    ],
  );
}

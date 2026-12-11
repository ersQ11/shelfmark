part of 'shelf_screen.dart';

class _ShelfScreenState extends State<ShelfScreen> {
  ReadingStatus? _filter;
  bool _localFilter = false;

  Future<void> _edit(ShelfEntry entry) async {
    final saved = await Navigator.push<ShelfEntry>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: Routes.form),
        builder: (_) => ShelfFormScreen(entry: entry),
      ),
    );
    if (saved != null && mounted) _notice('Reading progress saved');
  }

  Future<void> _delete(ShelfEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this book?'),
        content: Text(entry.bookTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      if (await context.read<ShelfModel>().remove(entry.id) == true) {
        _notice('Book removed');
      }
    } on ApiException catch (error) {
      _notice(requestMessage(error));
    }
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfModel>();
    final defaultFilter = context.select(
      (AccountModel account) => account.settings.filter,
    );
    final filter = _localFilter ? _filter : defaultFilter;
    final entries = shelf.forStatus(filter);
    return Column(
      children: [
        if (shelf.saving) const LinearProgressIndicator(),
        if (shelf.entries.isNotEmpty && shelf.error == null) _filters(filter),
        Expanded(
          child: RequestView(
            loading: shelf.loading,
            error: shelf.error,
            empty: entries.isEmpty,
            onRetry: shelf.load,
            emptyMessage: filter == null || shelf.entries.isEmpty
                ? 'Your shelf is empty. Find a book to start reading.'
                : 'No books match this status.',
            emptyAction: filter == null || shelf.entries.isEmpty
                ? 'Browse catalogue'
                : 'Show all books',
            onEmptyAction: filter == null || shelf.entries.isEmpty
                ? widget.openCatalogue
                : () => _choose(null),
            child: RefreshIndicator(
              onRefresh: shelf.load,
              child: LayoutBuilder(
                builder: (context, constraints) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  children: [
                    if (constraints.maxWidth >= 600)
                      Wrap(
                        children: [
                          for (final entry in entries)
                            SizedBox(
                              width: (constraints.maxWidth - 24) / 2,
                              child: _card(shelf, entry),
                            ),
                        ],
                      )
                    else
                      for (final entry in entries) _card(shelf, entry),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _choose(ReadingStatus? status) => setState(() {
    _localFilter = true;
    _filter = status;
  });

  Widget _filters(ReadingStatus? active) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        for (final status in [null, ...ReadingStatus.values])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(status?.label ?? 'All'),
              selected: status == active,
              onSelected: (_) => _choose(status),
            ),
          ),
      ],
    ),
  );

  Widget _card(ShelfModel model, ShelfEntry entry) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(model.titleFor(entry)),
          subtitle: Text(
            '${entry.status.label} · ${entry.pagesRead} pages\nTarget ${entry.targetDate.toIso8601String().split('T').first}',
          ),
          onTap: model.saving ? null : () => _edit(entry),
          trailing: PopupMenuButton<String>(
            enabled: !model.saving,
            onSelected: (action) async {
              if (action == 'edit') await _edit(entry);
              if (action == 'remove') await _delete(entry);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'remove', child: Text('Remove')),
            ],
          ),
        ),
        if (entry.note case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(note),
          ),
      ],
    ),
  );
}

part of 'book_detail_screen.dart';

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      if (!await launchUrl(
        Uri.https(Env.host, widget.book.key),
        mode: LaunchMode.externalApplication,
      )) {
        _notice('Could not open Open Library.');
      }
    } on Exception {
      _notice('Could not open Open Library.');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.push<ShelfEntry>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: Routes.form),
        builder: (_) => ShelfFormScreen(book: widget.book),
      ),
    );
    if (saved != null) _notice('Added to your shelf');
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final typography = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(Icons.menu_book_rounded, size: 56),
          ),
          const SizedBox(height: 16),
          Text(book.title, style: typography.headlineMedium),
          Text(book.byline, style: typography.titleMedium),
          if (book.year case final year?) Text('First published $year'),
          if (book.edition case final edition?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Edition · ${edition.title}'),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Add to shelf'),
          ),
          OutlinedButton.icon(
            onPressed: _opening ? null : _open,
            icon: _opening
                ? const CircularProgressIndicator.adaptive()
                : const Icon(Icons.open_in_new),
            label: const Text('Open in Open Library'),
          ),
        ],
      ),
    );
  }
}

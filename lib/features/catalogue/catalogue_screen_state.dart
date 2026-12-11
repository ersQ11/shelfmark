part of 'catalogue_screen.dart';

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueModel>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _query,
            onChanged: catalogue.type,
            onSubmitted: catalogue.search,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Search by title or author',
              hintText: CatalogueModel.defaultQuery,
            ),
          ),
        ),
        if (catalogue.savedAt case final saved?)
          ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(
              'Offline · saved results for “${catalogue.savedQuery ?? catalogue.query}”',
            ),
            subtitle: Text(
              'Saved ${MaterialLocalizations.of(context).formatCompactDate(saved.toLocal())}',
            ),
          ),
        Expanded(
          child: RequestView(
            loading: catalogue.loading && catalogue.books.isEmpty,
            error: catalogue.error,
            empty: catalogue.books.isEmpty,
            onRetry: () => catalogue.search(catalogue.query),
            emptyMessage: 'No books found for “${catalogue.query}”.',
            emptyAction: 'Try Jane Austen',
            onEmptyAction: () async {
              _query.clear();
              await catalogue.search(CatalogueModel.defaultQuery);
            },
            child: RefreshIndicator(
              onRefresh: () => catalogue.search(catalogue.query),
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _results(catalogue, wide: constraints.maxWidth >= 600),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _results(CatalogueModel catalogue, {required bool wide}) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    children: [
      if (wide)
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            children: [
              for (final book in catalogue.books)
                SizedBox(width: constraints.maxWidth / 2, child: _book(book)),
            ],
          ),
        )
      else
        for (final book in catalogue.books) _book(book),
      if (catalogue.pageError case final error?)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(requestMessage(error)),
        ),
      if (catalogue.hasMore)
        Padding(
          padding: const EdgeInsets.all(12),
          child: OutlinedButton(
            onPressed: catalogue.loading ? null : catalogue.next,
            child: catalogue.loading
                ? const CircularProgressIndicator.adaptive()
                : Text(
                    catalogue.pageError == null
                        ? 'Load more books'
                        : 'Retry next page',
                  ),
          ),
        ),
    ],
  );

  Widget _book(Book book) => Card(
    child: ListTile(
      leading: const Icon(Icons.auto_stories_outlined),
      title: Text(book.title),
      subtitle: Text(book.byline),
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(name: Routes.book),
          builder: (_) => BookDetailScreen(book: book),
        ),
      ),
    ),
  );
}

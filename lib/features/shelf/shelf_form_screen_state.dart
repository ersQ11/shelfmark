part of 'shelf_form_screen.dart';

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _pages = TextEditingController(
    text: '${widget.entry?.pagesRead ?? 0}',
  );
  late final _note = TextEditingController(text: widget.entry?.note ?? '');
  late final _date = TextEditingController(
    text: formatDate(widget.entry?.targetDate),
  );
  late ReadingStatus _status = widget.entry?.status ?? ReadingStatus.planned;
  late DateTime? _target = widget.entry?.targetDate;
  bool _dirty = false;
  bool _confirming = false;
  ApiException? _error;

  static String formatDate(DateTime? date) =>
      date?.toIso8601String().split('T').first ?? '';

  @override
  void dispose() {
    _pages.dispose();
    _note.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _target ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (date == null || !mounted) return;
    setState(() {
      _target = date;
      _date.text = formatDate(date);
      _dirty = true;
    });
  }

  Future<void> _discard() async {
    if (_confirming) return;
    _confirming = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _confirming = false;
    if (mounted && confirmed == true) Navigator.pop(context);
  }

  String? _validatePages(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');
    if (pages == null || pages < 0) {
      return 'Enter a whole number of zero or more';
    }
    if (_status == ReadingStatus.finished && pages == 0) {
      return 'Enter pages read for a finished book';
    }
    return null;
  }

  Future<void> _save() async {
    final shelf = context.read<ShelfModel>();
    if (shelf.saving || _form.currentState?.validate() != true) return;
    final target = _target;
    final key = widget.entry?.bookKey ?? widget.book?.key;
    final title = widget.entry?.bookTitle ?? widget.book?.title;
    if (target == null || key == null || title == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _error = null);
    try {
      final result = await shelf.save(
        ShelfEntry(
          id: widget.entry?.id ?? '',
          bookKey: key,
          bookTitle: title,
          status: _status,
          pagesRead: int.parse(_pages.text.trim()),
          targetDate: target,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        ),
      );
      if (mounted && result != null) Navigator.pop(context, result);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfModel>();
    return PopScope<ShelfEntry>(
      canPop: !_dirty && !shelf.saving,
      onPopInvokedWithResult: (popped, _) async {
        if (!popped && !shelf.saving) await _discard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry == null ? 'Add to shelf' : 'Edit reading'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _form,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: () {
                if (!_dirty) setState(() => _dirty = true);
              },
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.entry?.bookTitle ?? widget.book?.title ?? '',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ..._fields(shelf.saving),
                  if (_error case final error?) Text(requestMessage(error)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: shelf.saving || shelf.loading ? null : _save,
                    child: shelf.saving
                        ? const CircularProgressIndicator.adaptive()
                        : const Text('Save book'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool saving) => [
    DropdownButtonFormField<ReadingStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      isExpanded: true,
      items: [
        for (final status in ReadingStatus.values)
          DropdownMenuItem(value: status, child: Text(status.label)),
      ],
      onChanged: saving
          ? null
          : (status) {
              if (status != null) setState(() => _status = status);
            },
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _pages,
      enabled: !saving,
      decoration: const InputDecoration(labelText: 'Pages read'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      validator: _validatePages,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _date,
      readOnly: true,
      enabled: !saving,
      decoration: const InputDecoration(
        labelText: 'Target date',
        suffixIcon: Icon(Icons.event_outlined),
      ),
      onTap: _pickDate,
      validator: (_) => _target == null ? 'Choose a target date' : null,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _note,
      enabled: !saving,
      maxLines: 3,
      maxLength: 500,
      decoration: const InputDecoration(labelText: 'Reading note (optional)'),
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onFieldSubmitted: (_) => _save(),
    ),
  ];
}

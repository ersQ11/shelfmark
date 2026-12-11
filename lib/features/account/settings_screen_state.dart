part of 'settings_screen.dart';

class _SettingsScreenState extends State<SettingsScreen> {
  bool _takingPhoto = false;

  Future<void> _photo() async {
    if (_takingPhoto) return;
    final account = context.read<AccountModel>();
    setState(() => _takingPhoto = true);
    try {
      final permission = await Permission.camera.request();
      switch (permission) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
          if (!mounted) return;
          final photo = await ImagePicker().pickImage(
            source: ImageSource.camera,
            maxWidth: 800,
            requestFullMetadata: false,
          );
          if (photo == null || !mounted) return;
          final dir = await getApplicationDocumentsDirectory();
          if (!mounted) return;
          final path = '${dir.path}/profile-photo';
          final pending = File('$path.pending');
          await photo.saveTo(pending.path);
          await pending.rename(path);
          await FileImage(File(path)).evict();
          if (mounted) {
            await account.setSettings(
              account.settings.copyWith(photoPath: path),
            );
          }
        case PermissionStatus.permanentlyDenied:
          if (!mounted) return;
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Camera permission'),
              content: const Text(
                'Allow camera access in system settings to take a profile photo.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Open settings'),
                ),
              ],
            ),
          );
          if (confirmed == true && !await openAppSettings()) {
            _notice('Could not open system settings.');
          }
        case PermissionStatus.denied:
          _notice('Camera permission was denied.');
        case PermissionStatus.restricted:
          _notice('The system restricts camera access.');
        case PermissionStatus.provisional:
          _notice('Camera access is currently unavailable.');
      }
    } on PlatformException {
      _notice('Could not open the camera.');
    } on FileSystemException {
      _notice('Could not store the photo.');
    } on MissingPlatformDirectoryException {
      _notice('Could not find a folder for the photo.');
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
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
    final account = context.watch<AccountModel>();
    final settings = account.settings;
    final image = settings.photoPath;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 38,
            foregroundImage: image == null ? null : FileImage(File(image)),
            child: const Icon(Icons.person_outline),
          ),
        ),
        TextButton.icon(
          onPressed: account.busy || _takingPhoto ? null : _photo,
          icon: _takingPhoto
              ? const CircularProgressIndicator.adaptive()
              : const Icon(Icons.camera_alt_outlined),
          label: const Text('Take profile photo'),
        ),
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.dark,
          onChanged: account.busy
              ? null
              : (value) => account.setSettings(settings.copyWith(dark: value)),
        ),
        _filter(account),
        ListTile(
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              settings: const RouteSettings(name: Routes.about),
              builder: (_) => const AboutScreen(),
            ),
          ),
        ),
        if (account.error case final error?) Text(requestMessage(error)),
        FilledButton.tonal(
          onPressed: account.busy || _takingPhoto ? null : account.signOut,
          child: account.busy
              ? const CircularProgressIndicator.adaptive()
              : const Text('Sign out'),
        ),
      ],
    );
  }

  Widget _filter(AccountModel account) {
    final settings = account.settings;
    return DropdownButtonFormField<ReadingStatus?>(
      initialValue: settings.filter,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Default shelf filter'),
      items: [
        const DropdownMenuItem(value: null, child: Text('All books')),
        for (final status in ReadingStatus.values)
          DropdownMenuItem(value: status, child: Text(status.label)),
      ],
      onChanged: account.busy
          ? null
          : (value) =>
                account.setSettings(settings.copyWith(filter: () => value)),
    );
  }
}

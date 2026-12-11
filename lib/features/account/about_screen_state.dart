part of 'about_screen.dart';

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(future: _info, builder: _details),
  );

  Widget _details(BuildContext context, AsyncSnapshot<PackageInfo> snapshot) {
    final info = snapshot.data;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Shelfmark', style: Theme.of(context).textTheme.headlineMedium),
        ListTile(
          title: const Text('Version'),
          subtitle: Text(
            info == null
                ? (snapshot.hasError ? 'Unavailable' : 'Loading…')
                : '${info.version} (${info.buildNumber})',
          ),
        ),
        const ListTile(
          title: Text('Build'),
          subtitle: Text(
            kReleaseMode
                ? 'release'
                : kProfileMode
                ? 'profile'
                : 'debug',
          ),
        ),
        const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
        const ListTile(
          title: Text('Data mode'),
          subtitle: Text(Env.useFakes ? 'offline demo' : 'live API'),
        ),
        const ListTile(title: Text('Catalogue host'), subtitle: Text(Env.host)),
        const ListTile(
          title: Text('Shelf endpoint'),
          subtitle: Text(
            Env.shelfOrigin == '' ? 'Unconfigured' : Env.shelfOrigin,
          ),
        ),
        ListTile(
          title: const Text('Open-source licences'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Shelfmark',
            applicationVersion: info?.version,
          ),
        ),
      ],
    );
  }
}

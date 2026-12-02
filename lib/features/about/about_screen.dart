import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// О приложении: версия и сборка из package_info_plus, режим сборки,
/// окружение и хост из Env, лицензии.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.loadInfo = PackageInfo.fromPlatform});

  /// Откуда берётся информация о пакете. В тесте подставляем свою.
  final Future<PackageInfo> Function() loadInfo;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Future создаётся один раз в initState, а не в build:
  // иначе при каждой перерисовке запрос шёл бы заново.
  late final Future<PackageInfo> _info;

  @override
  void initState() {
    super.initState();
    _info = widget.loadInfo();
  }

  String get _mode =>
      kReleaseMode ? 'release' : (kProfileMode ? 'profile' : 'debug');

  String _version(AsyncSnapshot<PackageInfo> snapshot) {
    final info = snapshot.data;
    if (info != null) return '${info.version} (${info.buildNumber})';
    return snapshot.hasError ? 'unknown' : '...';
  }

  Widget _row(String title, String value) =>
      ListTile(title: Text(title), subtitle: Text(value));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final version = _version(snapshot);
          return ListView(
            children: [
              _row('Version', version),
              _row('Build mode', _mode),
              _row('Environment', Env.name),
              _row('Host', Env.host),
              ListTile(
                title: const Text('Licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Meal Planner',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

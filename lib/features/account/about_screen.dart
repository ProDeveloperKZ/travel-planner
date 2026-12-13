import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';
import 'widgets/about_info_tile.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.loadInfo, this.overrideTripsHost});

  final Future<PackageInfo> Function()? loadInfo;
  final String? overrideTripsHost;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _infoFuture;

  @override
  void initState() {
    super.initState();
    _infoFuture = (widget.loadInfo ?? PackageInfo.fromPlatform)();
  }

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final effectiveTripsHost = kDebugMode
        ? (widget.overrideTripsHost ?? Env.tripsHost)
        : Env.tripsHost;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _infoFuture,
        builder: (context, snapshot) => _AboutDetailsList(
          info: snapshot.data,
          buildMode: _buildMode,
          effectiveTripsHost: effectiveTripsHost,
        ),
      ),
    );
  }
}

class _AboutDetailsList extends StatelessWidget {
  const _AboutDetailsList({
    required this.info,
    required this.buildMode,
    required this.effectiveTripsHost,
  });

  final PackageInfo? info;
  final String buildMode;
  final String effectiveTripsHost;

  @override
  Widget build(BuildContext context) {
    final versionText = info == null
        ? '...'
        : '${info!.version} (${info!.buildNumber})';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AboutInfoTile(
          icon: Icons.verified_outlined,
          label: 'Version',
          value: versionText,
        ),
        AboutInfoTile(
          icon: Icons.build_outlined,
          label: 'Build mode',
          value: buildMode,
        ),
        const AboutInfoTile(
          icon: Icons.layers_outlined,
          label: 'Environment',
          value: Env.name,
        ),
        const AboutInfoTile(
          icon: Icons.public_outlined,
          label: 'Catalogue host',
          value: Env.useFakes
              ? '${Env.catalogueHost} (fakes)'
              : Env.catalogueHost,
        ),
        AboutInfoTile(
          icon: Icons.cloud_outlined,
          label: 'Trips host',
          value: Env.useFakes
              ? '$effectiveTripsHost (fakes)'
              : effectiveTripsHost,
        ),
        const Divider(),
        ListTile(
          key: const ValueKey('about-licenses-tile'),
          leading: const Icon(Icons.description_outlined),
          title: const Text('Open-source licences'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showLicensePage(
            context: context,
            applicationName: info?.appName ?? 'Travel Planner',
            applicationVersion: info?.version,
          ),
        ),
      ],
    );
  }
}

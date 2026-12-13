import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../catalogue/catalogue_model.dart';
import '../collection/collection_model.dart';
import 'about_screen.dart';
import 'auth_model.dart';
import 'settings_model.dart';
import 'widgets/dev_host_card.dart';
import 'widgets/profile_photo_card.dart';
import 'widgets/region_default_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.requestCameraPermission,
    this.pickImagePath,
    this.copyImage,
    this.openSettings,
  });

  final Future<PermissionStatus> Function()? requestCameraPermission;
  final Future<String?> Function(ImageSource source)? pickImagePath;
  final Future<String> Function(String sourcePath)? copyImage;
  final Future<bool> Function()? openSettings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<String> _persistToDocs(String sourcePath) async {
    final docs = await getApplicationDocumentsDirectory();
    final filename = Uri.file(sourcePath).pathSegments.last;
    final dot = filename.lastIndexOf('.');
    final ext = dot == -1 ? '.jpg' : filename.substring(dot);
    final dest = File(
      '${docs.path}${Platform.pathSeparator}avatar_profile$ext',
    );
    await File(sourcePath).copy(dest.path);
    return dest.path;
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    if (source == ImageSource.camera) {
      final status =
          await (widget.requestCameraPermission ?? Permission.camera.request)();
      if (!mounted) return;
      if (status.isPermanentlyDenied || status.isRestricted) {
        await _promptOpenSettings();
        return;
      }
      if (!status.isGranted && !status.isLimited) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission is required.')),
        );
        return;
      }
    }

    final picked = widget.pickImagePath != null
        ? await widget.pickImagePath!(source)
        : (await ImagePicker().pickImage(source: source, maxWidth: 800))?.path;
    if (picked == null || !mounted) return;

    final savedPath = await (widget.copyImage ?? _persistToDocs)(picked);
    if (!mounted) return;
    await context.read<SettingsModel>().setAvatarPath(savedPath);
  }

  Future<void> _promptOpenSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera permission blocked'),
        content: const Text(
          'Enable camera access in Android Settings to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) {
      await (widget.openSettings ?? openAppSettings)();
    }
  }

  Future<void> _pickDevHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final collection = context.read<CollectionModel>();
    final chosen = await showDevTripsHostDialog(
      context,
      currentHost: settings.devTripsHost ?? Env.tripsHost,
      defaultHost: Env.tripsHost,
    );
    if (chosen == null || !context.mounted) return;
    await settings.setDevTripsHost(chosen.isEmpty ? null : chosen);
    if (!context.mounted) return;
    await collection.load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final activeTripsHost = kDebugMode
        ? (settings.devTripsHost ?? Env.tripsHost)
        : Env.tripsHost;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProfilePhotoCard(
          avatarPath: settings.avatarPath,
          onChoosePhoto: () => unawaited(_choosePhoto()),
          onClearPhoto: () => unawaited(settings.setAvatarPath(null)),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            key: const ValueKey('dark-mode-switch'),
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (v) => unawaited(settings.setDark(v)),
          ),
        ),
        const SizedBox(height: 12),
        RegionDefaultCard(
          selectedRegion: settings.defaultRegion,
          onChanged: (r) {
            unawaited(settings.setDefaultRegion(r));
            unawaited(context.read<CatalogueModel>().setRegion(r));
          },
        ),
        const SizedBox(height: 12),
        if (kDebugMode) ...[
          DevHostCard(
            activeHost: activeTripsHost,
            onTap: () => unawaited(_pickDevHost(context)),
          ),
          const SizedBox(height: 12),
        ],
        _SettingsFooterCards(
          activeTripsHost: activeTripsHost,
          onSignOut: () => unawaited(context.read<AuthModel>().signOut()),
        ),
      ],
    );
  }
}

class _SettingsFooterCards extends StatelessWidget {
  const _SettingsFooterCards({
    required this.activeTripsHost,
    required this.onSignOut,
  });

  final String activeTripsHost;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          child: ListTile(
            key: const ValueKey('about-settings-tile'),
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text(
              'Version, build mode, environment, and licences',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => AboutScreen(overrideTripsHost: activeTripsHost),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            subtitle: const Text('Delete saved token from secure storage'),
            onTap: onSignOut,
          ),
        ),
      ],
    );
  }
}

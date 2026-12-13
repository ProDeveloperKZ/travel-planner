import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/prefs_store.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    SharedPreferencesAsync? prefs, {
    required this._dark,
    String? defaultRegion,
    String? avatarPath,
    String? devTripsHost,
    PrefsStore? store,
  }) : _store = store ?? SharedPrefsStore(prefs ?? SharedPreferencesAsync()),
       _defaultRegion = (defaultRegion == null || defaultRegion.isEmpty)
           ? 'All'
           : defaultRegion,
       _avatarPath = (avatarPath == null || avatarPath.isEmpty)
           ? null
           : avatarPath,
       _devTripsHost = (devTripsHost == null || devTripsHost.isEmpty)
           ? null
           : devTripsHost;

  static const String darkModeKey = 'darkMode';
  static const String defaultRegionKey = 'defaultRegion';
  static const String avatarPathKey = 'avatarPath';
  static const String devTripsHostKey = 'devTripsHost';

  final PrefsStore _store;

  bool _dark;
  String _defaultRegion;
  String? _avatarPath;
  String? _devTripsHost;

  bool get dark => _dark;
  String get defaultRegion => _defaultRegion;
  String? get avatarPath => _avatarPath;
  String? get devTripsHost => _devTripsHost;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _store.setBool(darkModeKey, value);
  }

  Future<void> setDefaultRegion(String region) async {
    final normalized = region.trim().isEmpty ? 'All' : region.trim();
    _defaultRegion = normalized;
    notifyListeners();
    await _store.setString(defaultRegionKey, normalized);
  }

  Future<void> setAvatarPath(String? path) async {
    final normalized = (path == null || path.isEmpty) ? null : path;
    _avatarPath = normalized;
    notifyListeners();
    if (normalized == null) {
      await _store.remove(avatarPathKey);
    } else {
      await _store.setString(avatarPathKey, normalized);
    }
  }

  Future<void> setDevTripsHost(String? host) async {
    final normalized = (host == null || host.trim().isEmpty)
        ? null
        : host.trim();
    _devTripsHost = normalized;
    notifyListeners();
    if (normalized == null) {
      await _store.remove(devTripsHostKey);
    } else {
      await _store.setString(devTripsHostKey, normalized);
    }
  }
}

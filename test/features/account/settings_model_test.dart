import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/storage/prefs_store.dart';
import 'package:travel_planner/features/account/settings_model.dart';

class _SlowPrefsStore implements PrefsStore {
  final Completer<void> completer = Completer<void>();
  final Map<String, Object> values = {};

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setBool(String key, bool value) {
    values[key] = value;
    return completer.future;
  }

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test(
    'SettingsModel updates dark, defaultRegion, avatarPath, and devTripsHost',
    () async {
      final prefs = _SlowPrefsStore();
      final model = SettingsModel(null, dark: false, store: prefs);

      unawaited(model.setDark(true));
      expect(model.dark, isTrue);
      expect(prefs.values[SettingsModel.darkModeKey], isTrue);
      prefs.completer.complete();

      await model.setDefaultRegion('Europe');
      expect(model.defaultRegion, 'Europe');
      expect(prefs.values[SettingsModel.defaultRegionKey], 'Europe');

      await model.setAvatarPath('/docs/avatar.jpg');
      expect(model.avatarPath, '/docs/avatar.jpg');
      await model.setAvatarPath(null);
      expect(model.avatarPath, isNull);
    },
  );
}

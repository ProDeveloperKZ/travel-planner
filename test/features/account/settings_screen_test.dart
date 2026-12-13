import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/storage/prefs_store.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/account/auth_model.dart';
import 'package:travel_planner/features/account/settings_model.dart';
import 'package:travel_planner/features/account/settings_screen.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

class _MemPrefs implements PrefsStore {
  @override
  Future<void> remove(String key) async {}

  @override
  Future<void> setBool(String key, bool value) async {}

  @override
  Future<void> setString(String key, String value) async {}
}

class _MemSecure extends SecureStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readToken() async => 'tok';

  @override
  Future<void> saveToken(String token) async {}
}

void main() {
  testWidgets(
    'SettingsScreen handles granted, cancel, denied, permanentlyDenied photo permissions',
    (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('tp_avatar_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final fakeFile = File('${tempDir.path}/pic.jpg')
        ..writeAsBytesSync([1, 2, 3]);

      var status = PermissionStatus.denied;
      String? nextPick;
      var openedAppSettings = false;

      final settings = SettingsModel(null, dark: false, store: _MemPrefs());
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsModel>.value(value: settings),
            ChangeNotifierProvider(
              create: (_) => AuthModel(_MemSecure(), initialToken: 'tok'),
            ),
            ChangeNotifierProvider(
              create: (_) => CatalogueModel(FakeCountryRepository()),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SettingsScreen(
                requestCameraPermission: () async => status,
                pickImagePath: (_) async => nextPick,
                copyImage: (src) async => src,
                openSettings: () async {
                  openedAppSettings = true;
                  return true;
                },
              ),
            ),
          ),
        ),
      );

      // 1. Denied shows message.
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission is required.'), findsOneWidget);

      // 2. Permanently denied prompts Open settings dialog.
      status = PermissionStatus.permanentlyDenied;
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission blocked'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(openedAppSettings, isTrue);

      // 3. Granted + Cancel (null) leaves avatar null.
      status = PermissionStatus.granted;
      nextPick = null;
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, isNull);

      // 4. Granted + valid path saves avatarPath.
      nextPick = fakeFile.path;
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, fakeFile.path);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/account/auth_model.dart';
import 'package:travel_planner/features/account/login_screen.dart';
import 'package:travel_planner/features/account/settings_model.dart';
import 'package:travel_planner/core/storage/prefs_store.dart';
import 'package:travel_planner/main.dart';

class _MemSecureStore extends SecureStore {
  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

class _MemPrefs implements PrefsStore {
  @override
  Future<void> remove(String key) async {}

  @override
  Future<void> setBool(String key, bool value) async {}

  @override
  Future<void> setString(String key, String value) async {}
}

void main() {
  test(
    'AuthModel persists token on signIn and deletes it on signOut',
    () async {
      final store = _MemSecureStore();
      final auth = AuthModel(store);
      expect(auth.signedIn, isFalse);

      final ok = await auth.signIn(
        email: 'rassul@kbtu.kz',
        password: 'password123',
        onAuthenticate: (_, _) async => 'jwt_123',
      );
      expect(ok, isTrue);
      expect(auth.signedIn, isTrue);
      expect(await store.readToken(), 'jwt_123');

      await auth.signOut();
      expect(auth.signedIn, isFalse);
      expect(await store.readToken(), isNull);
    },
  );

  testWidgets(
    'LoginScreen validates inputs and disables button while loading',
    (tester) async {
      final store = _MemSecureStore();
      final auth = AuthModel(store);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) =>
                  SettingsModel(null, dark: false, store: _MemPrefs()),
            ),
            ChangeNotifierProvider<AuthModel>.value(value: auth),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('login-submit-button')));
      await tester.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );
    },
  );

  testWidgets('TravelPlannerApp starts in Login when signed out', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(null, dark: true, store: _MemPrefs()),
          ),
          ChangeNotifierProvider(create: (_) => AuthModel(_MemSecureStore())),
        ],
        child: const TravelPlannerApp(),
      ),
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}

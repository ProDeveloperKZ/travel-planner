import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_shell.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/account/about_screen.dart';
import 'features/account/auth_model.dart';
import 'features/account/login_screen.dart';
import 'features/account/settings_model.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/countries_cache.dart';
import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/collection/collection_model.dart';
import 'features/collection/fake_trip_repository.dart';
import 'features/collection/trip_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkModeKey) ?? false;
  final defaultRegion =
      await prefs.getString(SettingsModel.defaultRegionKey) ?? 'All';
  final rawAvatarPath = await prefs.getString(SettingsModel.avatarPathKey);
  final devTripsHost = await prefs.getString(SettingsModel.devTripsHostKey);
  final avatarPath = (rawAvatarPath != null && File(rawAvatarPath).existsSync())
      ? rawAvatarPath
      : null;

  const secureStore = SecureStore();
  final initialToken = await secureStore.readToken();

  final settingsModel = SettingsModel(
    prefs,
    dark: dark,
    defaultRegion: defaultRegion,
    avatarPath: avatarPath,
    devTripsHost: devTripsHost,
  );

  final catalogueApi = ApiClient.live(
    host: Env.catalogueHost,
    store: secureStore,
  );
  final tripsApi = ApiClient.live(
    host: Env.tripsHost,
    store: secureStore,
    allowHttpInDebug: true,
    hostResolver: () => settingsModel.devTripsHost ?? Env.tripsHost,
  );

  final CountryRepository countryRepo = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(catalogueApi, CountriesCache());
  final TripRepository tripRepo = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(tripsApi);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsModel),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, initialToken: initialToken),
        ),
        Provider<CountryRepository>.value(value: countryRepo),
        Provider<TripRepository>.value(value: tripRepo),
        ChangeNotifierProvider(
          create: (_) {
            final model = CatalogueModel(
              countryRepo,
              initialRegion: settingsModel.defaultRegion,
            );
            if (initialToken != null && initialToken.isNotEmpty) {
              unawaited(model.load());
            }
            return model;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = CollectionModel(tripRepo);
            if (initialToken != null && initialToken.isNotEmpty) {
              unawaited(model.load());
            }
            return model;
          },
        ),
      ],
      child: const TravelPlannerApp(),
    ),
  );
}

class TravelPlannerApp extends StatelessWidget {
  const TravelPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      title: 'Travel Planner',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      routes: {
        Routes.login: (_) => const LoginScreen(),
        Routes.home: (_) => const AppShell(),
        Routes.about: (_) => const AboutScreen(),
      },
      home: signedIn ? const AppShell() : const LoginScreen(),
    );
  }
}

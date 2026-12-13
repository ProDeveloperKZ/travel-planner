import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_detail_screen.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/catalogue_screen.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/country_repository.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

class _RecoverableCountryRepo implements CountryRepository {
  bool shouldFail = true;
  final _delegate = FakeCountryRepository();

  @override
  Future<CountriesResult> getAll({Future<void>? cancelTrigger}) async {
    if (shouldFail) throw const NoConnectionException();
    return _delegate.getAll(cancelTrigger: cancelTrigger);
  }

  @override
  Future<List<Country>> searchByName(
    String query, {
    Future<void>? cancelTrigger,
  }) => _delegate.searchByName(query, cancelTrigger: cancelTrigger);

  @override
  Future<List<Country>> filterByRegion(
    String region, {
    Future<void>? cancelTrigger,
  }) => _delegate.filterByRegion(region, cancelTrigger: cancelTrigger);

  @override
  Future<Country> getByCode(String alpha3Code, {Future<void>? cancelTrigger}) =>
      _delegate.getByCode(alpha3Code, cancelTrigger: cancelTrigger);

  @override
  void close() {}
}

void main() {
  testWidgets('CatalogueScreen shows error state and recovers on Retry', (
    tester,
  ) async {
    final repo = _RecoverableCountryRepo();
    final model = CatalogueModel(repo);
    await model.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CountryRepository>.value(value: repo),
          ChangeNotifierProvider<CatalogueModel>.value(value: model),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
    expect(find.text('Italy'), findsOneWidget);
  });

  testWidgets('CatalogueScreen switches to GridView at 600px+ width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = FakeCountryRepository();
    final model = CatalogueModel(repo);
    await model.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<CatalogueModel>.value(
        value: model,
        child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('CatalogueDetailScreen handles map launcher false cleanly', (
    tester,
  ) async {
    final country = FakeCountryRepository.seedCountries.first;
    final repo = FakeCountryRepository();

    await tester.pumpWidget(
      Provider<CountryRepository>.value(
        value: repo,
        child: MaterialApp(
          home: CatalogueDetailScreen(
            country: country,
            launcher: (_) async => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Open on map'), 200);
    await tester.tap(find.text('Open on map'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open map link.'), findsOneWidget);
  });
}

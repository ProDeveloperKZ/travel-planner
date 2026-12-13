import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/collection/collection_model.dart';
import 'package:travel_planner/features/collection/collection_screen.dart';
import 'package:travel_planner/features/collection/fake_trip_repository.dart';
import 'package:travel_planner/features/collection/trip.dart';
import 'package:travel_planner/features/collection/trip_form_screen.dart';
import 'package:travel_planner/features/collection/trip_repository.dart';

class _RecoverableTripRepo implements TripRepository {
  bool shouldFail = true;
  final _delegate = FakeTripRepository();

  @override
  Future<List<Trip>> getAll({Future<void>? cancelTrigger}) async {
    if (shouldFail) throw const NoConnectionException();
    return _delegate.getAll();
  }

  @override
  Future<Trip> getById(String id, {Future<void>? cancelTrigger}) =>
      _delegate.getById(id);

  @override
  Future<Trip> create(Trip draft) => _delegate.create(draft);

  @override
  Future<Trip> update(Trip trip) => _delegate.update(trip);

  @override
  Future<void> delete(String id) => _delegate.delete(id);

  @override
  void close() {}
}

void main() {
  testWidgets('CollectionScreen shows error and recovers on Retry', (
    tester,
  ) async {
    final repo = _RecoverableTripRepo();
    final model = CollectionModel(repo);
    await model.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionModel>.value(
        value: model,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Cherry Blossom Kyoto'), findsOneWidget);
  });

  testWidgets(
    'TripFormScreen prompts PopScope only when dirty and saves cleanly',
    (tester) async {
      final model = CollectionModel(FakeTripRepository());
      await model.load();

      await tester.pumpWidget(
        ChangeNotifierProvider<CollectionModel>.value(
          value: model,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<Trip>(
                      builder: (_) => const TripFormScreen(),
                    ),
                  ),
                  child: const Text('Open form'),
                ),
              ),
            ),
          ),
        ),
      );

      // 1. Clean form pops without confirmation dialog.
      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Open form'), findsOneWidget);

      // 2. Dirty form asks before discarding.
      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('trip-title-field')),
        'Lisbon Surf Trip',
      );
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();

      // 3. Valid save never shows discard dialog.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(1), 'Portugal');
      await tester.enterText(fields.at(2), 'PRT');
      await tester.ensureVisible(
        find.byKey(const ValueKey('save-trip-button')),
      );
      await tester.tap(find.byKey(const ValueKey('save-trip-button')));
      await tester.pumpAndSettle();
      expect(find.text('Open form'), findsOneWidget);
      expect(model.items.any((t) => t.title == 'Lisbon Surf Trip'), isTrue);
    },
  );
}

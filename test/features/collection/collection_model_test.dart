import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/collection/collection_model.dart';
import 'package:travel_planner/features/collection/fake_trip_repository.dart';
import 'package:travel_planner/features/collection/trip.dart';

void main() {
  group('CollectionModel', () {
    test('loads trips, creates from server response, and deletes', () async {
      final model = CollectionModel(FakeTripRepository());
      await model.load();
      expect(model.items.length, 3);

      final created = await model.createTrip(
        Trip(
          id: '',
          title: 'Almaty Weekend',
          country: 'Kazakhstan',
          countryCode: 'KAZ',
          startDate: DateTime(2027, 9, 1),
          endDate: DateTime(2027, 9, 5),
          budget: 650,
          status: TripStatus.planned,
          rating: 5,
          notes: 'Shymbulak cable car.',
        ),
      );
      expect(created.id, '4');
      expect(model.items.first.id, '4');

      await model.deleteTrip('4');
      expect(model.items.any((t) => t.id == '4'), isFalse);
    });

    test('sets NoConnectionException when repository fails', () async {
      final model = CollectionModel(FakeTripRepository(fail: true));
      await model.load();
      expect(model.error, isA<NoConnectionException>());
      expect(model.items, isEmpty);
    });

    test(
      'business rule rejects duplicate trip to same country on same start date',
      () async {
        final model = CollectionModel(FakeTripRepository());
        await model.load();

        await expectLater(
          model.createTrip(
            Trip(
              id: '',
              title: 'Duplicate Kyoto',
              country: 'Japan',
              countryCode: 'JPN',
              startDate: DateTime(2027, 4, 2),
              endDate: DateTime(2027, 4, 8),
              budget: 1900,
              status: TripStatus.planned,
              rating: 4,
              notes: 'Should be blocked by business rule.',
            ),
          ),
          throwsA(isA<DuplicateTripException>()),
        );
      },
    );
  });
}

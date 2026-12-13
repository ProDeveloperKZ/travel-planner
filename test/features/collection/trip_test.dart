import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/collection/trip.dart';

void main() {
  group('Trip JSON serialization & derived properties', () {
    final validJson = {
      'id': '1',
      'title': 'Cherry Blossom Kyoto',
      'country': 'Japan',
      'countryCode': 'JPN',
      'startDate': '2027-04-02',
      'endDate': '2027-04-12',
      'budget': 2400,
      'status': 'planned',
      'rating': 5,
      'notes': 'JR Pass and Fushimi Inari.',
    };

    test('parses valid JSON, computes derived getters, and round-trips', () {
      final trip = Trip.fromJson(validJson);
      expect(trip.id, '1');
      expect(trip.budget, 2400.0);
      expect(trip.status, TripStatus.planned);
      expect(trip.durationDays, 11);
      expect(trip.dailyBudget, closeTo(2400.0 / 11, 0.01));
      expect(trip.timelineLabel(from: DateTime(2027, 3, 28)), 'In 5 days');

      final roundTrip = Trip.fromJson(trip.toJson());
      expect(roundTrip.title, trip.title);
      expect(roundTrip.startDate, trip.startDate);
      expect(roundTrip.rating, 5);

      final updated = trip.copyWith(status: TripStatus.booked);
      expect(updated.status, TripStatus.booked);
      expect(updated.title, trip.title);
    });

    test('throws TypeError when budget is a String instead of num', () {
      final bad = Map<String, dynamic>.from(validJson)..['budget'] = '2400';
      expect(() => Trip.fromJson(bad), throwsA(isA<TypeError>()));
    });
  });
}

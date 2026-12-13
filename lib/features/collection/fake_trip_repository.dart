import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Trip>? initialTrips,
  }) : _trips = List<Trip>.from(initialTrips ?? _defaultSeed);

  final bool fail;
  final Duration delay;
  final List<Trip> _trips;

  static final List<Trip> _defaultSeed = [
    Trip(
      id: '1',
      title: 'Cherry Blossom Kyoto',
      country: 'Japan',
      countryCode: 'JPN',
      startDate: DateTime(2027, 4, 2),
      endDate: DateTime(2027, 4, 12),
      budget: 2400,
      status: TripStatus.planned,
      rating: 5,
      notes: 'JR Pass, Fushimi Inari morning walk.',
    ),
    Trip(
      id: '2',
      title: 'Rome & Florence Heritage',
      country: 'Italy',
      countryCode: 'ITA',
      startDate: DateTime(2027, 5, 14),
      endDate: DateTime(2027, 5, 21),
      budget: 1850,
      status: TripStatus.booked,
      rating: 5,
      notes: 'Colosseum timed entry and Uffizi slot.',
    ),
    Trip(
      id: '3',
      title: 'Norwegian Fjords Cruise',
      country: 'Norway',
      countryCode: 'NOR',
      startDate: DateTime(2027, 7, 3),
      endDate: DateTime(2027, 7, 10),
      budget: 3100,
      status: TripStatus.planned,
      rating: 5,
      notes: 'Flamsbana railway and Geirangerfjord kayak.',
    ),
  ];

  Future<void> _guard() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (fail) {
      throw const NoConnectionException();
    }
  }

  @override
  Future<List<Trip>> getAll({Future<void>? cancelTrigger}) async {
    await _guard();
    return List<Trip>.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id, {Future<void>? cancelTrigger}) async {
    await _guard();
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    throw const NotFoundException();
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _guard();
    final nextId =
        (_trips
                    .map((t) => int.tryParse(t.id) ?? 0)
                    .fold<int>(0, (a, b) => a > b ? a : b) +
                1)
            .toString();
    final created = draft.copyWith(id: nextId);
    _trips.add(created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _guard();
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) {
      throw const NotFoundException();
    }
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _guard();
    final removed = _trips.where((t) => t.id == id).toList();
    if (removed.isEmpty) {
      throw const NotFoundException();
    }
    _trips.removeWhere((t) => t.id == id);
  }

  @override
  void close() {}
}

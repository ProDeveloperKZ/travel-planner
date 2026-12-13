import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class DuplicateTripException implements Exception {
  const DuplicateTripException(this.countryCode, this.startDate);

  final String countryCode;
  final DateTime startDate;

  @override
  String toString() =>
      'A trip to $countryCode on ${Trip.formatIsoDate(startDate)} already exists.';
}

class CollectionModel extends ChangeNotifier {
  CollectionModel(this._repository);

  final TripRepository _repository;

  bool _loading = false;
  bool _mutating = false;
  ApiException? _error;
  List<Trip> _items = const [];

  bool get loading => _loading;
  bool get mutating => _mutating;
  ApiException? get error => _error;
  List<Trip> get items => _items;

  bool isDuplicateTrip(
    String countryCode,
    DateTime startDate, {
    String? excludeId,
  }) {
    final targetCode = countryCode.trim().toUpperCase();
    final targetDate = Trip.formatIsoDate(startDate);
    return _items.any(
      (trip) =>
          trip.id != excludeId &&
          trip.countryCode.toUpperCase() == targetCode &&
          Trip.formatIsoDate(trip.startDate) == targetDate,
    );
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.getAll();
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Trip> createTrip(Trip draft) async {
    if (isDuplicateTrip(draft.countryCode, draft.startDate)) {
      throw DuplicateTripException(draft.countryCode, draft.startDate);
    }
    _mutating = true;
    notifyListeners();
    try {
      final created = await _repository.create(draft);
      _items = [created, ..._items];
      return created;
    } finally {
      _mutating = false;
      notifyListeners();
    }
  }

  Future<Trip> updateTrip(Trip trip) async {
    if (isDuplicateTrip(trip.countryCode, trip.startDate, excludeId: trip.id)) {
      throw DuplicateTripException(trip.countryCode, trip.startDate);
    }
    _mutating = true;
    notifyListeners();
    try {
      final saved = await _repository.update(trip);
      _items = [
        for (final existing in _items)
          if (existing.id == saved.id) saved else existing,
      ];
      return saved;
    } finally {
      _mutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteTrip(String id) async {
    _mutating = true;
    notifyListeners();
    try {
      await _repository.delete(id);
      _items = _items.where((t) => t.id != id).toList();
    } finally {
      _mutating = false;
      notifyListeners();
    }
  }
}

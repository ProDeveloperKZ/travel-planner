import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll({Future<void>? cancelTrigger});
  Future<Trip> getById(String id, {Future<void>? cancelTrigger});
  Future<Trip> create(Trip draft);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
  void close();
}

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Trip>> getAll({Future<void>? cancelTrigger}) async {
    final decoded = await _api.get('/trips', cancelTrigger: cancelTrigger);
    try {
      final list = decoded as List<dynamic>;
      return list
          .map((item) => Trip.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('trips list field type mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('trips list format error: $e');
    }
  }

  @override
  Future<Trip> getById(String id, {Future<void>? cancelTrigger}) async {
    final decoded = await _api.get(
      '/trips/${Uri.encodeComponent(id)}',
      cancelTrigger: cancelTrigger,
    );
    try {
      return Trip.fromJson(decoded as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('trips/$id field type mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('trips/$id format error: $e');
    }
  }

  @override
  Future<Trip> create(Trip draft) async {
    final decoded = await _api.post(
      '/trips',
      body: draft.toJson(includeId: false),
      expectedStatuses: const [201],
    );
    try {
      return Trip.fromJson(decoded as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('trips/create field type mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('trips/create format error: $e');
    }
  }

  @override
  Future<Trip> update(Trip trip) async {
    final decoded = await _api.put(
      '/trips/${Uri.encodeComponent(trip.id)}',
      body: trip.toJson(),
      expectedStatuses: const [200],
    );
    try {
      return Trip.fromJson(decoded as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('trips/${trip.id} update mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('trips/${trip.id} update format error: $e');
    }
  }

  @override
  Future<void> delete(String id) {
    return _api.delete(
      '/trips/${Uri.encodeComponent(id)}',
      expectedStatuses: const [200, 204],
    );
  }

  @override
  void close() => _api.close();
}

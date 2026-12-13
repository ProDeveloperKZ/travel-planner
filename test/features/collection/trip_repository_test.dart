import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/collection/trip.dart';
import 'package:travel_planner/features/collection/trip_repository.dart';

class _MemSecureStore extends SecureStore {
  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<String?> readToken() async => 'tok';

  @override
  Future<void> clear() async {}
}

Map<String, dynamic> _sampleTripMap({Object budget = 2400.0}) => {
  'id': '1',
  'title': 'Cherry Blossom Kyoto',
  'country': 'Japan',
  'countryCode': 'JPN',
  'startDate': '2027-04-02',
  'endDate': '2027-04-12',
  'budget': budget,
  'status': 'planned',
  'rating': 5,
  'notes': 'JR Pass',
};

void main() {
  group('HttpTripRepository', () {
    HttpTripRepository buildRepo(
      Future<http.Response> Function(http.Request) handler,
    ) {
      return HttpTripRepository(
        ApiClient(
          MockClient(handler),
          host: 'api.example.com',
          store: _MemSecureStore(),
        ),
      );
    }

    test('supports full CRUD (201 create, 200 update, 204 delete)', () async {
      final draft = Trip.fromJson(_sampleTripMap());
      final created = await buildRepo((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Content-Type'], contains('application/json'));
        return http.Response(jsonEncode(_sampleTripMap()), 201);
      }).create(draft);
      expect(created.id, '1');

      final updated = await buildRepo((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/trips/1');
        return http.Response(
          jsonEncode(_sampleTripMap()..['status'] = 'booked'),
          200,
        );
      }).update(created);
      expect(updated.status, TripStatus.booked);

      await buildRepo((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/trips/1');
        return http.Response('', 204);
      }).delete('1');
    });

    test('maps 404, 500, SocketException, and field TypeError', () async {
      await expectLater(
        buildRepo((_) async => http.Response('', 404)).getAll(),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        buildRepo((_) async => http.Response('', 500)).getAll(),
        throwsA(isA<ServerException>()),
      );
      await expectLater(
        buildRepo((_) async => throw const SocketException('offline')).getAll(),
        throwsA(isA<NoConnectionException>()),
      );
      await expectLater(
        buildRepo(
          (_) async =>
              http.Response(jsonEncode([_sampleTripMap(budget: 'bad')]), 200),
        ).getAll(),
        throwsA(isA<BadResponseException>()),
      );
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/catalogue/countries_cache.dart';
import 'package:travel_planner/features/catalogue/country_repository.dart';

class _MemSecureStore extends SecureStore {
  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<String?> readToken() async => 'test-token';

  @override
  Future<void> clear() async {}
}

CountriesCache _tempCache() {
  final dir = Directory.systemTemp.createTempSync('countries_cache_test_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return CountriesCache(directoryProvider: () async => dir);
}

Map<String, dynamic> _sampleCountryMap({
  String code = 'JPN',
  Object population = 125836021,
}) => {
  'alpha3Code': code,
  'alpha2Code': code.substring(0, 2),
  'name': 'Japan',
  'nativeName': '日本',
  'region': 'Asia',
  'subregion': 'Eastern Asia',
  'capital': 'Tokyo',
  'population': population,
  'area': 377930,
  'flag': '🇯🇵',
  'flags': {
    'png': 'https://flagcdn.com/w320/jp.png',
    'svg': 'https://flagcdn.com/jp.svg',
  },
  'currencies': [
    {'code': 'JPY', 'name': 'Japanese yen', 'symbol': '¥'},
  ],
  'languages': [
    {'name': 'Japanese', 'nativeName': '日本語', 'iso639_1': 'ja'},
  ],
  'timezones': ['UTC+09:00'],
  'latlng': [36, 138],
};

void main() {
  group('HttpCountryRepository', () {
    test(
      'maps 404, 500, SocketException, and field TypeError cleanly',
      () async {
        HttpCountryRepository buildRepo(
          Future<http.Response> Function(http.Request) handler,
        ) {
          final api = ApiClient(
            MockClient(handler),
            host: 'countries.dev',
            store: _MemSecureStore(),
          );
          return HttpCountryRepository(api, _tempCache());
        }

        await expectLater(
          buildRepo((_) async => http.Response('', 404)).getAll(),
          throwsA(isA<NotFoundException>()),
        );
        await expectLater(
          buildRepo((_) async => http.Response('', 500)).getAll(),
          throwsA(isA<ServerException>()),
        );
        await expectLater(
          buildRepo((_) async => throw const SocketException('offline'))
              .getAll(),
          throwsA(isA<NoConnectionException>()),
        );
        await expectLater(
          buildRepo(
            (_) async => http.Response(
              jsonEncode([_sampleCountryMap(population: 'bad-type')]),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            ),
          ).getAll(),
          throwsA(isA<BadResponseException>()),
        );
      },
    );

    test(
      'falls back to disk cache on NoConnectionException when saved',
      () async {
        final cache = _tempCache();
        var online = true;
        final api = ApiClient(
          MockClient((_) async {
            if (!online) throw const SocketException('offline');
            return http.Response(
              jsonEncode([_sampleCountryMap()]),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
          host: 'countries.dev',
          store: _MemSecureStore(),
        );
        final repo = HttpCountryRepository(api, cache);

        final first = await repo.getAll();
        expect(first.fromCache, isFalse);
        expect(first.items.single.name, 'Japan');

        online = false;
        final cached = await repo.getAll();
        expect(cached.fromCache, isTrue);
        expect(cached.items.single.alpha3Code, 'JPN');
        expect(cached.savedAt, isNotNull);
      },
    );
  });
}

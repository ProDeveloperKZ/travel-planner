import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'countries_cache.dart';
import 'country.dart';

typedef CountriesResult = ({
  List<Country> items,
  bool fromCache,
  DateTime? savedAt,
});

abstract interface class CountryRepository {
  Future<CountriesResult> getAll({Future<void>? cancelTrigger});
  Future<List<Country>> searchByName(
    String query, {
    Future<void>? cancelTrigger,
  });
  Future<List<Country>> filterByRegion(
    String region, {
    Future<void>? cancelTrigger,
  });
  Future<Country> getByCode(String alpha3Code, {Future<void>? cancelTrigger});
  void close();
}

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final CountriesCache _cache;

  @override
  Future<CountriesResult> getAll({Future<void>? cancelTrigger}) async {
    try {
      final decoded = await _api.get(
        '/countries',
        cancelTrigger: cancelTrigger,
      );
      final fresh = _parseList(decoded, resource: 'countries');
      await _cache.save(fresh);
      return (items: fresh, fromCache: false, savedAt: null);
    } on NoConnectionException {
      final snapshot = await _cache.load();
      if (snapshot == null) rethrow;
      return (
        items: snapshot.items,
        fromCache: true,
        savedAt: snapshot.savedAt,
      );
    }
  }

  @override
  Future<List<Country>> searchByName(
    String query, {
    Future<void>? cancelTrigger,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return (await getAll(cancelTrigger: cancelTrigger)).items;
    }
    try {
      final decoded = await _api.get(
        '/name/${Uri.encodeComponent(trimmed)}',
        cancelTrigger: cancelTrigger,
      );
      return _parseList(decoded, resource: 'countries/name/$trimmed');
    } on NotFoundException {
      return const [];
    }
  }

  @override
  Future<List<Country>> filterByRegion(
    String region, {
    Future<void>? cancelTrigger,
  }) async {
    final normalized = region.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'all') {
      return (await getAll(cancelTrigger: cancelTrigger)).items;
    }
    final decoded = await _api.get(
      '/region/${Uri.encodeComponent(normalized)}',
      cancelTrigger: cancelTrigger,
    );
    return _parseList(decoded, resource: 'countries/region/$normalized');
  }

  @override
  Future<Country> getByCode(
    String alpha3Code, {
    Future<void>? cancelTrigger,
  }) async {
    final code = alpha3Code.trim();
    final decoded = await _api.get(
      '/alpha/${Uri.encodeComponent(code)}',
      cancelTrigger: cancelTrigger,
    );
    try {
      final map = decoded is List<dynamic>
          ? decoded.first as Map<String, dynamic>
          : decoded as Map<String, dynamic>;
      return Country.fromJson(map);
    } on TypeError catch (e) {
      throw BadResponseException('countries/$code field type mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('countries/$code format error: $e');
    } on StateError catch (e) {
      throw BadResponseException('countries/$code empty response: $e');
    }
  }

  List<Country> _parseList(dynamic decoded, {required String resource}) {
    try {
      final list = decoded as List<dynamic>;
      return list
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('$resource field type mismatch: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$resource format error: $e');
    }
  }

  @override
  void close() => _api.close();
}

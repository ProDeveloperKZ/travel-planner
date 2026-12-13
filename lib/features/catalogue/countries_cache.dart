import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'country.dart';

typedef CountriesSnapshot = ({List<Country> items, DateTime? savedAt});

class CountriesCache {
  CountriesCache({
    Future<Directory> Function()? directoryProvider,
    this.fileName = 'countries_cache.json',
    DateTime Function()? clock,
  }) : _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory,
       _clock = clock ?? DateTime.now;

  final Future<Directory> Function() _directoryProvider;
  final String fileName;
  final DateTime Function() _clock;

  Future<File> _cacheFile() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$fileName');
  }

  Future<void> save(List<Country> countries) async {
    final file = await _cacheFile();
    final payload = {
      'savedAt': _clock().toIso8601String(),
      'items': [for (final c in countries) c.toJson()],
    };
    await file.writeAsString(jsonEncode(payload));
  }

  Future<CountriesSnapshot?> load() async {
    try {
      final file = await _cacheFile();
      if (!file.existsSync()) {
        return null;
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        final items = decoded
            .map((item) => Country.fromJson(item as Map<String, dynamic>))
            .toList();
        return (items: items, savedAt: null);
      }
      final map = decoded as Map<String, dynamic>;
      final savedAtRaw = map['savedAt'] as String?;
      final savedAt = savedAtRaw == null ? null : DateTime.parse(savedAtRaw);
      final list = map['items'] as List<dynamic>;
      final items = list
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();
      return (items: items, savedAt: savedAt);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on IOException {
      return null;
    }
  }
}

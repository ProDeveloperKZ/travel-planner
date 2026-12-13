import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'country.dart';

class CountriesCache {
  CountriesCache({
    Future<Directory> Function()? directoryProvider,
    this.fileName = 'countries_cache.json',
  }) : _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;
  final String fileName;

  Future<File> _cacheFile() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$fileName');
  }

  Future<void> save(List<Country> countries) async {
    final file = await _cacheFile();
    final payload = [for (final c in countries) c.toJson()];
    await file.writeAsString(jsonEncode(payload));
  }

  Future<List<Country>?> load() async {
    try {
      final file = await _cacheFile();
      if (!file.existsSync()) {
        return null;
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on IOException {
      return null;
    }
  }
}

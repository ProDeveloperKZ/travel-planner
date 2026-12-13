import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

void main() {
  group('Country JSON serialization', () {
    final validJson = {
      'alpha3Code': 'JPN',
      'alpha2Code': 'JP',
      'name': 'Japan',
      'nativeName': '日本',
      'region': 'Asia',
      'subregion': 'Eastern Asia',
      'capital': 'Tokyo',
      'population': 125836021,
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
      'maps': {
        'googleMaps': 'https://www.google.com/maps/place/Japan',
        'openStreetMaps': 'https://www.openstreetmap.org/relation/382313',
      },
    };

    test('parses nested objects, derived getters, and round-trips toJson', () {
      final country = Country.fromJson(validJson);
      expect(country.alpha3Code, 'JPN');
      expect(country.currencies.first.code, 'JPY');
      expect(country.languages.first.name, 'Japanese');
      expect(country.density, closeTo(332.96, 0.01));
      expect(country.primaryCurrencyLabel, 'Japanese yen (JPY ¥)');
      expect(country.languagesSummary, 'Japanese');

      final roundTrip = Country.fromJson(country.toJson());
      expect(roundTrip.name, country.name);
      expect(roundTrip.area, 377930.0);
      expect(roundTrip.capital, 'Tokyo');

      final copied = country.copyWith(capital: 'Kyoto');
      expect(copied.capital, 'Kyoto');
      expect(copied.alpha3Code, 'JPN');
    });

    test(
      'throws TypeError when population is wrong type (String instead of num)',
      () {
        final badJson = Map<String, dynamic>.from(validJson)
          ..['population'] = '125836021';
        expect(() => Country.fromJson(badJson), throwsA(isA<TypeError>()));
      },
    );
  });
}

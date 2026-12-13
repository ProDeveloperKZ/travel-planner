import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static const List<Country> seedCountries = [
    Country(
      alpha3Code: 'JPN',
      alpha2Code: 'JP',
      name: 'Japan',
      nativeName: '日本',
      region: 'Asia',
      subregion: 'Eastern Asia',
      capital: 'Tokyo',
      population: 125836021,
      area: 377930,
      flagEmoji: '🇯🇵',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/jp.png',
        svg: 'https://flagcdn.com/jp.svg',
      ),
      currencies: [
        CountryCurrency(code: 'JPY', name: 'Japanese yen', symbol: '¥'),
      ],
      languages: [
        CountryLanguage(name: 'Japanese', nativeName: '日本語', iso639_1: 'ja'),
      ],
      timezones: ['UTC+09:00'],
      latlng: [36.0, 138.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Japan',
        openStreetMaps: 'https://www.openstreetmap.org/relation/382313',
      ),
    ),
    Country(
      alpha3Code: 'ITA',
      alpha2Code: 'IT',
      name: 'Italy',
      nativeName: 'Italia',
      region: 'Europe',
      subregion: 'Southern Europe',
      capital: 'Rome',
      population: 59554023,
      area: 301336,
      flagEmoji: '🇮🇹',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/it.png',
        svg: 'https://flagcdn.com/it.svg',
      ),
      currencies: [CountryCurrency(code: 'EUR', name: 'Euro', symbol: '€')],
      languages: [
        CountryLanguage(
          name: 'Italian',
          nativeName: 'Italiano',
          iso639_1: 'it',
        ),
      ],
      timezones: ['UTC+01:00'],
      latlng: [42.8333, 12.8333],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Italy',
        openStreetMaps: 'https://www.openstreetmap.org/relation/365331',
      ),
    ),
    Country(
      alpha3Code: 'KAZ',
      alpha2Code: 'KZ',
      name: 'Kazakhstan',
      nativeName: 'Қазақстан',
      region: 'Asia',
      subregion: 'Central Asia',
      capital: 'Astana',
      population: 18754440,
      area: 2724900,
      flagEmoji: '🇰🇿',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/kz.png',
        svg: 'https://flagcdn.com/kz.svg',
      ),
      currencies: [
        CountryCurrency(code: 'KZT', name: 'Kazakhstani tenge', symbol: '₸'),
      ],
      languages: [
        CountryLanguage(
          name: 'Kazakh',
          nativeName: 'қазақ тілі',
          iso639_1: 'kk',
        ),
        CountryLanguage(name: 'Russian', nativeName: 'Русский', iso639_1: 'ru'),
      ],
      timezones: ['UTC+05:00'],
      latlng: [48.0, 68.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Kazakhstan',
        openStreetMaps: 'https://www.openstreetmap.org/relation/214665',
      ),
    ),
    Country(
      alpha3Code: 'NOR',
      alpha2Code: 'NO',
      name: 'Norway',
      nativeName: 'Norge',
      region: 'Europe',
      subregion: 'Northern Europe',
      capital: 'Oslo',
      population: 5379475,
      area: 323802,
      flagEmoji: '🇳🇴',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/no.png',
        svg: 'https://flagcdn.com/no.svg',
      ),
      currencies: [
        CountryCurrency(code: 'NOK', name: 'Norwegian krone', symbol: 'kr'),
      ],
      languages: [
        CountryLanguage(name: 'Norwegian', nativeName: 'Norsk', iso639_1: 'no'),
      ],
      timezones: ['UTC+01:00'],
      latlng: [62.0, 10.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Norway',
        openStreetMaps: 'https://www.openstreetmap.org/relation/2978650',
      ),
    ),
    Country(
      alpha3Code: 'CAN',
      alpha2Code: 'CA',
      name: 'Canada',
      nativeName: 'Canada',
      region: 'Americas',
      subregion: 'North America',
      capital: 'Ottawa',
      population: 38005238,
      area: 9984670,
      flagEmoji: '🇨🇦',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/ca.png',
        svg: 'https://flagcdn.com/ca.svg',
      ),
      currencies: [
        CountryCurrency(code: 'CAD', name: 'Canadian dollar', symbol: '\$'),
      ],
      languages: [
        CountryLanguage(name: 'English', nativeName: 'English', iso639_1: 'en'),
        CountryLanguage(name: 'French', nativeName: 'Français', iso639_1: 'fr'),
      ],
      timezones: ['UTC-05:00'],
      latlng: [60.0, -95.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Canada',
        openStreetMaps: 'https://www.openstreetmap.org/relation/1428125',
      ),
    ),
    Country(
      alpha3Code: 'MAR',
      alpha2Code: 'MA',
      name: 'Morocco',
      nativeName: 'المغرب',
      region: 'Africa',
      subregion: 'Northern Africa',
      capital: 'Rabat',
      population: 36910558,
      area: 446550,
      flagEmoji: '🇲🇦',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/ma.png',
        svg: 'https://flagcdn.com/ma.svg',
      ),
      currencies: [
        CountryCurrency(code: 'MAD', name: 'Moroccan dirham', symbol: 'د.م.'),
      ],
      languages: [
        CountryLanguage(name: 'Arabic', nativeName: 'العربية', iso639_1: 'ar'),
      ],
      timezones: ['UTC'],
      latlng: [32.0, -5.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/Morocco',
        openStreetMaps: 'https://www.openstreetmap.org/relation/3630439',
      ),
    ),
    Country(
      alpha3Code: 'NZL',
      alpha2Code: 'NZ',
      name: 'New Zealand',
      nativeName: 'New Zealand',
      region: 'Oceania',
      subregion: 'Australia and New Zealand',
      capital: 'Wellington',
      population: 5084300,
      area: 270467,
      flagEmoji: '🇳🇿',
      flags: CountryFlags(
        png: 'https://flagcdn.com/w320/nz.png',
        svg: 'https://flagcdn.com/nz.svg',
      ),
      currencies: [
        CountryCurrency(code: 'NZD', name: 'New Zealand dollar', symbol: '\$'),
      ],
      languages: [
        CountryLanguage(name: 'English', nativeName: 'English', iso639_1: 'en'),
        CountryLanguage(
          name: 'Māori',
          nativeName: 'te reo Māori',
          iso639_1: 'mi',
        ),
      ],
      timezones: ['UTC+12:00'],
      latlng: [-41.0, 174.0],
      maps: CountryMaps(
        googleMaps: 'https://www.google.com/maps/place/New+Zealand',
        openStreetMaps: 'https://www.openstreetmap.org/relation/556706',
      ),
    ),
  ];

  Future<void> _guard(Future<void>? cancelTrigger) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (fail) {
      throw const NoConnectionException();
    }
  }

  @override
  Future<CountriesResult> getAll({Future<void>? cancelTrigger}) async {
    await _guard(cancelTrigger);
    return (
      items: List<Country>.unmodifiable(seedCountries),
      fromCache: false,
      savedAt: null,
    );
  }

  @override
  Future<List<Country>> searchByName(
    String query, {
    Future<void>? cancelTrigger,
  }) async {
    await _guard(cancelTrigger);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return seedCountries;
    return seedCountries
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();
  }

  @override
  Future<List<Country>> filterByRegion(
    String region, {
    Future<void>? cancelTrigger,
  }) async {
    await _guard(cancelTrigger);
    final r = region.trim().toLowerCase();
    if (r.isEmpty || r == 'all') return seedCountries;
    return seedCountries.where((c) => c.region.toLowerCase() == r).toList();
  }

  @override
  Future<Country> getByCode(
    String alpha3Code, {
    Future<void>? cancelTrigger,
  }) async {
    await _guard(cancelTrigger);
    final target = alpha3Code.trim().toUpperCase();
    for (final c in seedCountries) {
      if (c.alpha3Code.toUpperCase() == target) return c;
    }
    throw const NotFoundException();
  }

  @override
  void close() {}
}

class CountryFlags {
  const CountryFlags({required this.png, required this.svg});

  factory CountryFlags.fromJson(Map<String, dynamic> json) {
    return CountryFlags(
      png: json['png'] as String,
      svg: json['svg'] as String? ?? '',
    );
  }

  final String png;
  final String svg;

  CountryFlags copyWith({String? png, String? svg}) =>
      CountryFlags(png: png ?? this.png, svg: svg ?? this.svg);

  Map<String, dynamic> toJson() => {'png': png, 'svg': svg};
}

class CountryCurrency {
  const CountryCurrency({
    required this.code,
    required this.name,
    required this.symbol,
  });

  factory CountryCurrency.fromJson(Map<String, dynamic> json) {
    return CountryCurrency(
      code: json['code'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String? ?? '',
    );
  }

  final String code;
  final String name;
  final String symbol;

  CountryCurrency copyWith({String? code, String? name, String? symbol}) {
    return CountryCurrency(
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
  };
}

class CountryLanguage {
  const CountryLanguage({
    required this.name,
    required this.nativeName,
    this.iso639_1,
  });

  factory CountryLanguage.fromJson(Map<String, dynamic> json) {
    return CountryLanguage(
      name: json['name'] as String,
      nativeName: json['nativeName'] as String? ?? '',
      iso639_1: json['iso639_1'] as String?,
    );
  }

  final String name;
  final String nativeName;
  final String? iso639_1;

  CountryLanguage copyWith({
    String? name,
    String? nativeName,
    String? iso639_1,
  }) {
    return CountryLanguage(
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      iso639_1: iso639_1 ?? this.iso639_1,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'nativeName': nativeName,
    if (iso639_1 != null) 'iso639_1': iso639_1,
  };
}

class CountryMaps {
  const CountryMaps({required this.googleMaps, required this.openStreetMaps});

  factory CountryMaps.fromJson(Map<String, dynamic> json) {
    return CountryMaps(
      googleMaps: json['googleMaps'] as String,
      openStreetMaps: json['openStreetMaps'] as String? ?? '',
    );
  }

  final String googleMaps;
  final String openStreetMaps;

  CountryMaps copyWith({String? googleMaps, String? openStreetMaps}) {
    return CountryMaps(
      googleMaps: googleMaps ?? this.googleMaps,
      openStreetMaps: openStreetMaps ?? this.openStreetMaps,
    );
  }

  Map<String, dynamic> toJson() => {
    'googleMaps': googleMaps,
    'openStreetMaps': openStreetMaps,
  };
}

class Country {
  const Country({
    required this.alpha3Code,
    required this.alpha2Code,
    required this.name,
    required this.nativeName,
    required this.region,
    required this.subregion,
    required this.population,
    required this.flags,
    required this.currencies,
    required this.languages,
    required this.timezones,
    required this.latlng,
    this.capital,
    this.area,
    this.flagEmoji,
    this.maps,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final rawCurrencies = json['currencies'] as List<dynamic>?;
    final rawLanguages = json['languages'] as List<dynamic>?;
    final rawTimezones = json['timezones'] as List<dynamic>?;
    final rawLatLng = json['latlng'] as List<dynamic>?;
    final rawMaps = json['maps'] as Map<String, dynamic>?;

    return Country(
      alpha3Code: json['alpha3Code'] as String,
      alpha2Code: json['alpha2Code'] as String,
      name: json['name'] as String,
      nativeName: json['nativeName'] as String? ?? (json['name'] as String),
      region: json['region'] as String,
      subregion: json['subregion'] as String? ?? '',
      capital: json['capital'] as String?,
      population: (json['population'] as num).toInt(),
      area: (json['area'] as num?)?.toDouble(),
      flagEmoji: json['flag'] as String?,
      flags: CountryFlags.fromJson(json['flags'] as Map<String, dynamic>),
      currencies: rawCurrencies == null
          ? const []
          : rawCurrencies
                .map((c) => CountryCurrency.fromJson(c as Map<String, dynamic>))
                .toList(),
      languages: rawLanguages == null
          ? const []
          : rawLanguages
                .map((l) => CountryLanguage.fromJson(l as Map<String, dynamic>))
                .toList(),
      timezones: rawTimezones == null
          ? const []
          : rawTimezones.map((t) => t as String).toList(),
      latlng: rawLatLng == null
          ? const []
          : rawLatLng.map((n) => (n as num).toDouble()).toList(),
      maps: rawMaps == null ? null : CountryMaps.fromJson(rawMaps),
    );
  }

  final String alpha3Code;
  final String alpha2Code;
  final String name;
  final String nativeName;
  final String region;
  final String subregion;
  final String? capital;
  final int population;
  final double? area;
  final String? flagEmoji;
  final CountryFlags flags;
  final List<CountryCurrency> currencies;
  final List<CountryLanguage> languages;
  final List<String> timezones;
  final List<double> latlng;
  final CountryMaps? maps;

  double? get density =>
      (area != null && area! > 0) ? population / area! : null;

  String get mapUrl {
    final m = maps;
    if (m != null && m.googleMaps.isNotEmpty) {
      return m.googleMaps;
    }
    if (latlng.length >= 2) {
      return 'https://www.openstreetmap.org/?mlat=${latlng[0]}&mlon=${latlng[1]}#map=5/${latlng[0]}/${latlng[1]}';
    }
    return 'https://www.openstreetmap.org/search?query=${Uri.encodeComponent(name)}';
  }

  String get primaryCurrencyLabel {
    if (currencies.isEmpty) return 'N/A';
    final first = currencies.first;
    return first.symbol.isEmpty
        ? '${first.name} (${first.code})'
        : '${first.name} (${first.code} ${first.symbol})';
  }

  String get languagesSummary =>
      languages.isEmpty ? 'N/A' : languages.map((l) => l.name).join(', ');

  Country copyWith({
    String? alpha3Code,
    String? alpha2Code,
    String? name,
    String? nativeName,
    String? region,
    String? subregion,
    String? capital,
    int? population,
    double? area,
    String? flagEmoji,
    CountryFlags? flags,
    List<CountryCurrency>? currencies,
    List<CountryLanguage>? languages,
    List<String>? timezones,
    List<double>? latlng,
    CountryMaps? maps,
  }) {
    return Country(
      alpha3Code: alpha3Code ?? this.alpha3Code,
      alpha2Code: alpha2Code ?? this.alpha2Code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      region: region ?? this.region,
      subregion: subregion ?? this.subregion,
      capital: capital ?? this.capital,
      population: population ?? this.population,
      area: area ?? this.area,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      flags: flags ?? this.flags,
      currencies: currencies ?? this.currencies,
      languages: languages ?? this.languages,
      timezones: timezones ?? this.timezones,
      latlng: latlng ?? this.latlng,
      maps: maps ?? this.maps,
    );
  }

  Map<String, dynamic> toJson() => {
    'alpha3Code': alpha3Code,
    'alpha2Code': alpha2Code,
    'name': name,
    'nativeName': nativeName,
    'region': region,
    'subregion': subregion,
    if (capital != null) 'capital': capital,
    'population': population,
    if (area != null) 'area': area,
    if (flagEmoji != null) 'flag': flagEmoji,
    'flags': flags.toJson(),
    'currencies': [for (final c in currencies) c.toJson()],
    'languages': [for (final l in languages) l.toJson()],
    'timezones': timezones,
    'latlng': latlng,
    if (maps != null) 'maps': maps?.toJson(),
  };
}

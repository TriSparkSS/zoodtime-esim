import 'package:flutter/material.dart';

enum ContinentId {
  europe,
  northAmerica,
  middleEast,
  asia,
  southAmerica,
  africa,
}

class RegionDestination {
  const RegionDestination({
    required this.id,
    required this.name,
    required this.continent,
    required this.colors,
    required this.countryCodes,
    required this.openCountryId,
  });

  final String id;
  final String name;
  final ContinentId continent;
  final List<Color> colors;
  final List<String> countryCodes;
  final String openCountryId;

  int get countryCount => countryCodes.length;
}

const regionalDestinations = <RegionDestination>[
  RegionDestination(
    id: 'europe',
    name: 'Europe',
    continent: ContinentId.europe,
    colors: [Color(0xFFE8D7F8), Color(0xFFD6C6F0), Color(0xFFF3E9FF)],
    openCountryId: 'de',
    countryCodes: [
      'al', 'at', 'ba', 'be', 'bg', 'ch', 'cy', 'cz', 'de', 'dk', 'ee',
      'es', 'fi', 'fr', 'gb', 'gi', 'gr', 'hr', 'hu', 'ie', 'is', 'it',
      'li', 'lt', 'lu', 'lv', 'md', 'me', 'mk', 'mt', 'nl', 'no', 'pl',
      'pt', 'ro', 'rs', 'se', 'si', 'sk', 'ua', 'xk',
    ],
  ),
  RegionDestination(
    id: 'north-america',
    name: 'North America',
    continent: ContinentId.northAmerica,
    colors: [Color(0xFFD8ECFA), Color(0xFFC5DFF6), Color(0xFFEAF5FF)],
    openCountryId: 'us',
    countryCodes: ['us', 'ca', 'mx'],
  ),
  RegionDestination(
    id: 'middle-east',
    name: 'Middle East',
    continent: ContinentId.middleEast,
    colors: [Color(0xFFF8E3C8), Color(0xFFF3D3B0), Color(0xFFFFF1DE)],
    openCountryId: 'ae',
    countryCodes: [
      'ae', 'il', 'qa', 'jo', 'sa', 'kw', 'om', 'eg', 'tr', 'tn',
    ],
  ),
  RegionDestination(
    id: 'asia',
    name: 'Asia',
    continent: ContinentId.asia,
    colors: [Color(0xFFD9EEF8), Color(0xFFC7E4F4), Color(0xFFEEF8FF)],
    openCountryId: 'in',
    countryCodes: [
      'hk', 'id', 'in', 'jp', 'sg', 'kr', 'cn', 'th', 'tw', 'pk',
      'ph', 'my', 'lk', 'kz',
    ],
  ),
  RegionDestination(
    id: 'south-america',
    name: 'South America',
    continent: ContinentId.southAmerica,
    colors: [Color(0xFFF8E6C8), Color(0xFFF3D7A8), Color(0xFFFFF4DF)],
    openCountryId: 'br',
    countryCodes: [
      'ar', 'bo', 'br', 'cl', 'co', 'ec', 'pe', 'py', 'uy',
    ],
  ),
  RegionDestination(
    id: 'africa',
    name: 'Africa',
    continent: ContinentId.africa,
    colors: [Color(0xFFF7E4B8), Color(0xFFF0D48A), Color(0xFFFFF3D4)],
    openCountryId: 'za',
    countryCodes: [
      'za', 'zm', 'bw', 'ke', 'sn', 'cd', 'cf', 'cg', 'ci', 'cm',
      'sz', 'td', 'lr', 'tz', 'ug', 'mg', 'ml', 'mu', 'mw', 'ne',
      'ng', 'ga', 'gh', 'gw', 'ma',
    ],
  ),
];

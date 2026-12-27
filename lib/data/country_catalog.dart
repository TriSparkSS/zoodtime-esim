import '../models/country.dart';

/// Destinations shown on Home. Admin images from the countries API overlay
/// this list automatically when `image_url` is present.
const catalogCountryCodes = <String>[
  'PR', 'HK', 'PT', 'HN', 'PY', 'HR', 'HU', 'QA', 'ID', 'IE', 'IL', 'AE',
  'IN', 'ZA', 'IS', 'IT', 'AL', 'AM', 'AR', 'AT', 'ZM', 'AU', 'AZ', 'RO',
  'BA', 'RS', 'BE', 'BG', 'JO', 'JP', 'BO', 'SA', 'BR', 'SC', 'SE', 'SG',
  'BW', 'SI', 'SK', 'KE', 'SN', 'KG', 'CA', 'CD', 'SV', 'CF', 'CG', 'CH',
  'CI', 'KR', 'SZ', 'CL', 'CM', 'CN', 'KW', 'CO', 'CR', 'KZ', 'TD', 'TH',
  'CY', 'CZ', 'TN', 'LI', 'TR', 'LK', 'DE', 'TW', 'LR', 'TZ', 'DK', 'LT',
  'LU', 'LV', 'UA', 'UG', 'MA', 'MD', 'ME', 'MG', 'US', 'EC', 'MK', 'ML',
  'EE', 'EG', 'UY', 'UZ', 'MT', 'MU', 'MW', 'MX', 'MY', 'ES', 'NE', 'NG',
  'NI', 'NL', 'NO', 'FI', 'FR', 'NZ', 'GA', 'GB', 'OM', 'GH', 'GI', 'GR',
  'GT', 'GU', 'GW', 'PA', 'XK', 'PE', 'PH', 'PK', 'PL',
];

const catalogCountryNames = <String, String>{
  'ae': 'United Arab Emirates',
  'al': 'Albania',
  'am': 'Armenia',
  'ar': 'Argentina',
  'at': 'Austria',
  'au': 'Australia',
  'az': 'Azerbaijan',
  'ba': 'Bosnia and Herzegovina',
  'be': 'Belgium',
  'bg': 'Bulgaria',
  'bo': 'Bolivia',
  'br': 'Brazil',
  'bw': 'Botswana',
  'ca': 'Canada',
  'cd': 'DR Congo',
  'cf': 'Central African Republic',
  'cg': 'Congo',
  'ch': 'Switzerland',
  'ci': 'Côte d’Ivoire',
  'cl': 'Chile',
  'cm': 'Cameroon',
  'cn': 'China',
  'co': 'Colombia',
  'cr': 'Costa Rica',
  'cy': 'Cyprus',
  'cz': 'Czechia',
  'de': 'Germany',
  'dk': 'Denmark',
  'ec': 'Ecuador',
  'ee': 'Estonia',
  'eg': 'Egypt',
  'es': 'Spain',
  'fi': 'Finland',
  'fr': 'France',
  'ga': 'Gabon',
  'gb': 'United Kingdom',
  'gh': 'Ghana',
  'gi': 'Gibraltar',
  'gr': 'Greece',
  'gt': 'Guatemala',
  'gu': 'Guam',
  'gw': 'Guinea-Bissau',
  'hk': 'Hong Kong',
  'hn': 'Honduras',
  'hr': 'Croatia',
  'hu': 'Hungary',
  'id': 'Indonesia',
  'ie': 'Ireland',
  'il': 'Israel',
  'in': 'India',
  'is': 'Iceland',
  'it': 'Italy',
  'jo': 'Jordan',
  'jp': 'Japan',
  'ke': 'Kenya',
  'kg': 'Kyrgyzstan',
  'kr': 'South Korea',
  'kw': 'Kuwait',
  'kz': 'Kazakhstan',
  'li': 'Liechtenstein',
  'lk': 'Sri Lanka',
  'lr': 'Liberia',
  'lt': 'Lithuania',
  'lu': 'Luxembourg',
  'lv': 'Latvia',
  'ma': 'Morocco',
  'md': 'Moldova',
  'me': 'Montenegro',
  'mg': 'Madagascar',
  'mk': 'North Macedonia',
  'ml': 'Mali',
  'mt': 'Malta',
  'mu': 'Mauritius',
  'mw': 'Malawi',
  'mx': 'Mexico',
  'my': 'Malaysia',
  'ne': 'Niger',
  'ng': 'Nigeria',
  'ni': 'Nicaragua',
  'nl': 'Netherlands',
  'no': 'Norway',
  'nz': 'New Zealand',
  'om': 'Oman',
  'pa': 'Panama',
  'pe': 'Peru',
  'ph': 'Philippines',
  'pk': 'Pakistan',
  'pl': 'Poland',
  'pr': 'Puerto Rico',
  'pt': 'Portugal',
  'py': 'Paraguay',
  'qa': 'Qatar',
  'ro': 'Romania',
  'rs': 'Serbia',
  'sa': 'Saudi Arabia',
  'sc': 'Seychelles',
  'se': 'Sweden',
  'sg': 'Singapore',
  'si': 'Slovenia',
  'sk': 'Slovakia',
  'sn': 'Senegal',
  'sv': 'El Salvador',
  'sz': 'Eswatini',
  'td': 'Chad',
  'th': 'Thailand',
  'tn': 'Tunisia',
  'tr': 'Turkey',
  'tw': 'Taiwan',
  'tz': 'Tanzania',
  'ua': 'Ukraine',
  'ug': 'Uganda',
  'us': 'United States',
  'uy': 'Uruguay',
  'uz': 'Uzbekistan',
  'xk': 'Kosovo',
  'za': 'South Africa',
  'zm': 'Zambia',
};

List<Country> mergeCatalogCountries(List<Country> apiCountries) {
  final byId = <String, Country>{
    for (final country in apiCountries)
      if (!country.isRegional && !country.isGlobal)
        country.id.toLowerCase(): country,
  };

  final merged = <Country>[
    for (final code in catalogCountryCodes)
      _overlay(code.toLowerCase(), byId[code.toLowerCase()]),
  ];

  for (final country in apiCountries) {
    if (country.isRegional || country.isGlobal) continue;
    final exists = merged.any((item) => item.id == country.id);
    if (!exists) merged.add(country);
  }

  merged.sort((a, b) => a.name.compareTo(b.name));
  return merged;
}

Country _overlay(String id, Country? api) {
  final name = (api?.name.isNotEmpty ?? false)
      ? api!.name
      : (catalogCountryNames[id] ?? id.toUpperCase());
  return Country(
    id: id,
    name: name,
    flag: api?.flag ?? '',
    region: api?.region ?? '',
    startingPrice: api?.startingPrice ?? 0,
    networksAvailable: api?.networksAvailable ?? 0,
    imageUrl: api?.imageUrl ?? '',
    isPopular: true,
  );
}

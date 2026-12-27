import '../models/country.dart';
import '../models/user_profile.dart';

/// Destination cover photos (Unsplash) + country metadata.
const mockCountries = <Country>[
  Country(
    id: 'jp',
    name: 'Japan',
    flag: '🇯🇵',
    region: 'Asia',
    startingPrice: 3.90,
    networksAvailable: 3,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'us',
    name: 'United States',
    flag: '🇺🇸',
    region: 'North America',
    startingPrice: 4.50,
    networksAvailable: 4,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1485738422979-f5c462d49f74?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'gb',
    name: 'United Kingdom',
    flag: '🇬🇧',
    region: 'Europe',
    startingPrice: 3.50,
    networksAvailable: 3,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'fr',
    name: 'France',
    flag: '🇫🇷',
    region: 'Europe',
    startingPrice: 3.20,
    networksAvailable: 3,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'th',
    name: 'Thailand',
    flag: '🇹🇭',
    region: 'Asia',
    startingPrice: 2.90,
    networksAvailable: 2,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1528183429752-a97d2817626f?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'ae',
    name: 'United Arab Emirates',
    flag: '🇦🇪',
    region: 'Middle East',
    startingPrice: 5.00,
    networksAvailable: 2,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1512453979798-5ea833ffdfea?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'au',
    name: 'Australia',
    flag: '🇦🇺',
    region: 'Oceania',
    startingPrice: 4.20,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d9?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'de',
    name: 'Germany',
    flag: '🇩🇪',
    region: 'Europe',
    startingPrice: 3.40,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1467269204594-59904b4cbd49?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'it',
    name: 'Italy',
    flag: '🇮🇹',
    region: 'Europe',
    startingPrice: 3.30,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'es',
    name: 'Spain',
    flag: '🇪🇸',
    region: 'Europe',
    startingPrice: 3.10,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1543783207-ec64e4d95325?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'kr',
    name: 'South Korea',
    flag: '🇰🇷',
    region: 'Asia',
    startingPrice: 3.80,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'sg',
    name: 'Singapore',
    flag: '🇸🇬',
    region: 'Asia',
    startingPrice: 3.60,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1525625293386-3fda9985d7d6?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'tr',
    name: 'Turkey',
    flag: '🇹🇷',
    region: 'Europe',
    startingPrice: 3.90,
    networksAvailable: 2,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1524231757912-21f4fe3a7200?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'br',
    name: 'Brazil',
    flag: '🇧🇷',
    region: 'South America',
    startingPrice: 4.00,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1483729558449-99ef09a8c325?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'mx',
    name: 'Mexico',
    flag: '🇲🇽',
    region: 'North America',
    startingPrice: 3.70,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1518659526054-9541405a0d4b?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'in',
    name: 'India',
    flag: '🇮🇳',
    region: 'Asia',
    startingPrice: 2.50,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'ca',
    name: 'Canada',
    flag: '🇨🇦',
    region: 'North America',
    startingPrice: 4.40,
    networksAvailable: 3,
    imageUrl:
        'https://images.unsplash.com/photo-1503614472-8c93d56e92ce?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'nl',
    name: 'Netherlands',
    flag: '🇳🇱',
    region: 'Europe',
    startingPrice: 3.25,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1534351590666-13e3e96b5017?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'pt',
    name: 'Portugal',
    flag: '🇵🇹',
    region: 'Europe',
    startingPrice: 3.00,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1555881403-bb4bd3a4b0b4?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'id',
    name: 'Indonesia',
    flag: '🇮🇩',
    region: 'Asia',
    startingPrice: 2.70,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'ru',
    name: 'Russia',
    flag: '🇷🇺',
    region: 'Europe',
    startingPrice: 3.10,
    networksAvailable: 3,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1513326738677-b964603b136d?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'tj',
    name: 'Tajikistan',
    flag: '🇹🇯',
    region: 'Asia',
    startingPrice: 2.40,
    networksAvailable: 2,
    isPopular: true,
    imageUrl:
        'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'uz',
    name: 'Uzbekistan',
    flag: '🇺🇿',
    region: 'Asia',
    startingPrice: 2.60,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'kz',
    name: 'Kazakhstan',
    flag: '🇰🇿',
    region: 'Asia',
    startingPrice: 2.90,
    networksAvailable: 2,
    imageUrl:
        'https://images.unsplash.com/photo-1596422846543-75c6fc197f07?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'eu',
    name: 'Europe',
    flag: '🇪🇺',
    region: 'Europe',
    startingPrice: 12.90,
    networksAvailable: 35,
    isRegional: true,
    isPopular: true,
    scope: PlanScope.regional,
    imageUrl:
        'https://images.unsplash.com/photo-1467269204594-59904b4cbd49?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'as',
    name: 'Asia',
    flag: '🌏',
    region: 'Asia',
    startingPrice: 14.90,
    networksAvailable: 20,
    isRegional: true,
    scope: PlanScope.regional,
    imageUrl:
        'https://images.unsplash.com/photo-1464817739973-0128fe77aaa1?auto=format&fit=crop&w=800&q=80',
  ),
  Country(
    id: 'gl',
    name: 'Global',
    flag: '🌍',
    region: 'Worldwide',
    startingPrice: 29.90,
    networksAvailable: 100,
    isGlobal: true,
    isPopular: true,
    scope: PlanScope.global,
    imageUrl:
        'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80',
  ),
];

const mockRegionalBundles = <RegionalBundle>[
  RegionalBundle(
    id: 'eu-30',
    title: 'Europe 30-Day Plan',
    subtitle: '35+ countries · 10 GB shared',
    countries: 35,
    startingPrice: 12.90,
    flag: '🇪🇺',
    imageUrl:
        'https://images.unsplash.com/photo-1467269204594-59904b4cbd49?auto=format&fit=crop&w=800&q=80',
  ),
  RegionalBundle(
    id: 'asia-multi',
    title: 'Asia Multi-Country',
    subtitle: '20 destinations · flexible data',
    countries: 20,
    startingPrice: 14.90,
    flag: '🌏',
    imageUrl:
        'https://images.unsplash.com/photo-1464817739973-0128fe77aaa1?auto=format&fit=crop&w=800&q=80',
  ),
  RegionalBundle(
    id: 'global-pass',
    title: 'Global Pass',
    subtitle: '100+ countries · roam freely',
    countries: 100,
    startingPrice: 29.90,
    flag: '🌍',
    imageUrl:
        'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80',
  ),
];

const mockPromoBanners = <PromoBanner>[
  PromoBanner(
    id: 'p1',
    titleKey: 'promoCashbackTitle',
    subtitleKey: 'promoCashbackSubtitle',
    colorA: 0xFF0B1F3A,
    colorB: 0xFF0D9488,
    icon: 'wifi',
  ),
  PromoBanner(
    id: 'p2',
    titleKey: 'promoInviteTitle',
    subtitleKey: 'promoInviteSubtitle',
    colorA: 0xFFFF6B4A,
    colorB: 0xFFFF8F6B,
    icon: 'connect',
  ),
  PromoBanner(
    id: 'p3',
    titleKey: 'promoTrialTitle',
    subtitleKey: 'promoTrialSubtitle',
    colorA: 0xFF1E3A5F,
    colorB: 0xFF6366F1,
    icon: 'phone',
  ),
];

import '../models/country.dart';

/// Generates a realistic plan catalog for a country.
List<DataPlan> plansForCountry(String countryId) {
  final local = countryId == 'tr'
      ? const [
          DataPlan(
            id: 'tr-1gb-7',
            countryId: 'tr',
            name: 'Starter',
            dataGb: 1,
            validityDays: 7,
            price: 3.90,
            scope: PlanScope.local,
          ),
          DataPlan(
            id: 'tr-3gb-15',
            countryId: 'tr',
            name: 'Explorer',
            dataGb: 3,
            validityDays: 15,
            price: 7.90,
            scope: PlanScope.local,
          ),
          DataPlan(
            id: 'tr-5gb-30',
            countryId: 'tr',
            name: 'Traveler',
            dataGb: 5,
            validityDays: 30,
            price: 10.90,
            scope: PlanScope.local,
          ),
          DataPlan(
            id: 'tr-10gb-30',
            countryId: 'tr',
            name: 'Nomad',
            dataGb: 10,
            validityDays: 30,
            price: 13.90,
            scope: PlanScope.local,
            badge: 'Popular',
            isRecommended: true,
          ),
          DataPlan(
            id: 'tr-20gb-30',
            countryId: 'tr',
            name: 'Value',
            dataGb: 20,
            validityDays: 30,
            price: 19.90,
            scope: PlanScope.local,
            badge: 'Best Value',
          ),
        ]
      : [
          DataPlan(
            id: '$countryId-1gb-7',
            countryId: countryId,
            name: 'Starter',
            dataGb: 1,
            validityDays: 7,
            price: _money(_base(countryId) * 0.85),
            scope: PlanScope.local,
          ),
          DataPlan(
            id: '$countryId-3gb-15',
            countryId: countryId,
            name: 'Explorer',
            dataGb: 3,
            validityDays: 15,
            price: _money(_base(countryId) * 1.55),
            scope: PlanScope.local,
          ),
          DataPlan(
            id: '$countryId-5gb-30',
            countryId: countryId,
            name: 'Traveler',
            dataGb: 5,
            validityDays: 30,
            price: _money(_base(countryId) * 2.2),
            scope: PlanScope.local,
          ),
          DataPlan(
            id: '$countryId-10gb-30',
            countryId: countryId,
            name: 'Nomad',
            dataGb: 10,
            validityDays: 30,
            price: _money(_base(countryId) * 3.2),
            scope: PlanScope.local,
            badge: 'Popular',
            isRecommended: true,
          ),
          DataPlan(
            id: '$countryId-20gb-30',
            countryId: countryId,
            name: 'Value',
            dataGb: 20,
            validityDays: 30,
            price: _money(_base(countryId) * 4.4),
            scope: PlanScope.local,
            badge: 'Best Value',
          ),
        ];

  final regional = [
    DataPlan(
      id: '$countryId-reg-5',
      countryId: countryId,
      name: 'Regional Lite',
      dataGb: 5,
      validityDays: 30,
      price: _money(_base(countryId) * 3.8),
      scope: PlanScope.regional,
      badge: 'Multi-country',
    ),
    DataPlan(
      id: '$countryId-reg-10',
      countryId: countryId,
      name: 'Regional Plus',
      dataGb: 10,
      validityDays: 30,
      price: _money(_base(countryId) * 5.5),
      scope: PlanScope.regional,
      isRecommended: true,
      badge: 'Recommended',
    ),
  ];

  final global = [
    DataPlan(
      id: '$countryId-glob-3',
      countryId: countryId,
      name: 'Global Lite',
      dataGb: 3,
      validityDays: 15,
      price: _money(_base(countryId) * 6.0),
      scope: PlanScope.global,
    ),
    DataPlan(
      id: '$countryId-glob-10',
      countryId: countryId,
      name: 'Global Pro',
      dataGb: 10,
      validityDays: 30,
      price: _money(_base(countryId) * 9.5),
      scope: PlanScope.global,
      isRecommended: true,
      badge: 'Worldwide',
    ),
  ];

  return [...local, ...regional, ...global];
}

double _money(double value) => (value * 100).round() / 100;

double _base(String countryId) {
  const map = {
    'jp': 3.90,
    'us': 4.50,
    'gb': 3.50,
    'fr': 3.20,
    'th': 2.90,
    'ae': 5.00,
    'au': 4.20,
    'de': 3.40,
    'it': 3.30,
    'es': 3.10,
    'kr': 3.80,
    'sg': 3.60,
    'tr': 3.90,
    'eu': 12.90,
    'as': 14.90,
  };
  return map[countryId] ?? 3.50;
}

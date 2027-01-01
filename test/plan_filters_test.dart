import 'package:esimnew/data/plan_filters.dart';
import 'package:esimnew/models/country.dart';
import 'package:flutter_test/flutter_test.dart';

DataPlan _plan(
  double gb,
  int days,
  double price, {
  PlanScope scope = PlanScope.regional,
  String location = 'DE,FR,IT',
}) =>
    DataPlan(
      id: '$gb-$days-$price',
      countryId: 'de',
      name: scope == PlanScope.global ? 'Global' : 'Plan',
      dataGb: gb,
      validityDays: days,
      price: price,
      scope: scope,
      location: location,
    );

List<(double, int)> _shown(
  List<DataPlan> plans,
  PlanScope scope, [
  String? regionId,
]) => [
  for (final plan in filterPlansForBrowse(
    plans: plans,
    scope: scope,
    regionId: regionId,
  ))
    (plan.dataGb, plan.validityDays),
];

void main() {
  test('Europe hides short plans that cost more than longer ones', () {
    // Prices seen in the app, where 1 day cost more than 15 or 30 days.
    final plans = [
      _plan(1, 1, 1.36),
      _plan(2, 1, 2.21),
      _plan(3, 1, 3.15),
      _plan(3, 15, 2.79, location: 'DE,FR,IT,ES'),
      _plan(3, 30, 2.96),
      _plan(5, 1, 4.93),
      _plan(5, 30, 4.64),
      _plan(10, 1, 8.48),
      _plan(10, 30, 8.34),
    ];
    expect(_shown(plans, PlanScope.regional, 'europe'), [
      (1, 1),
      (2, 1),
      (3, 15),
      (3, 30),
      (5, 30),
      (10, 30),
    ]);
  });

  test('global and single-country plans follow the same rule', () {
    for (final (scope, location) in [
      (PlanScope.global, 'DE,US,JP,ZA'),
      (PlanScope.local, 'DE'),
    ]) {
      final plans = [
        _plan(3, 1, 3.15, scope: scope, location: location),
        _plan(3, 15, 2.79, scope: scope, location: location),
        _plan(5, 7, 4, scope: scope, location: location),
        _plan(5, 30, 6, scope: scope, location: location),
      ];
      expect(_shown(plans, scope), [(3, 15), (5, 7), (5, 30)]);
    }
  });

  test('a regional plan is named after its region', () {
    expect(regionForPlan(_plan(1, 1, 1))?.id, 'europe');
    expect(regionForPlan(_plan(1, 1, 1, location: 'US,CA,MX'))?.id,
        'north-america');
    expect(regionForPlan(_plan(1, 1, 1, location: 'XX,YY')), isNull);
  });
}

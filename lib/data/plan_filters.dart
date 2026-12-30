import '../models/country.dart';
import 'region_catalog.dart';

PlanScope classifyPlanScope(
  String name,
  List<String> locationCodes, {
  PlanScope? fallback,
}) {
  final n = name.toLowerCase();
  if (n.contains('global') ||
      n.contains('worldwide') ||
      n.contains('world wide')) {
    return PlanScope.global;
  }

  if (locationCodes.length <= 1) return fallback ?? PlanScope.local;

  var continents = 0;
  for (final region in regionalDestinations) {
    if (locationCodes.any(region.countryCodes.contains)) continents++;
  }
  if (continents >= 4) return PlanScope.global;
  return PlanScope.regional;
}

PlanScope planScopeFromQuery(String? raw) {
  return switch (raw) {
    'regional' => PlanScope.regional,
    'global' => PlanScope.global,
    _ => PlanScope.local,
  };
}

List<DataPlan> filterPlansForBrowse({
  required List<DataPlan> plans,
  required PlanScope scope,
  String? regionId,
}) {
  if (scope == PlanScope.local) {
    // The API also returns multi-country packages that include this country.
    // Mixing them in puts unrelated prices behind the same data/days options.
    final local = [
      for (final plan in plans)
        if (classifyPlanScope(
              plan.name,
              plan.locationCodes,
              fallback: plan.scope,
            ) ==
            PlanScope.local)
          plan,
    ];
    // Some countries are only covered by multi-country packages.
    return local.isEmpty ? plans : _withoutPoorValue(local);
  }

  final region = regionId == null
      ? null
      : regionalDestinations.where((item) => item.id == regionId).firstOrNull;

  return [
    for (final plan in plans)
      if (_matchesBrowseScope(plan, scope, region)) plan,
  ];
}

/// Drops plans that are beaten by a longer plan with the same data at the same
/// or a lower price, e.g. 3 GB / 1 day at $4.73 next to 3 GB / 15 days at
/// $4.01. Only valid for plans with the same coverage.
List<DataPlan> _withoutPoorValue(List<DataPlan> plans) {
  bool isBeaten(DataPlan plan) => plans.any(
        (other) =>
            (other.dataGb - plan.dataGb).abs() < 0.0005 &&
            other.currency == plan.currency &&
            other.validityDays > plan.validityDays &&
            other.price > 0 &&
            other.price <= plan.price,
      );
  return [
    for (final plan in plans)
      if (!isBeaten(plan)) plan,
  ];
}

bool _matchesBrowseScope(
  DataPlan plan,
  PlanScope scope,
  RegionDestination? region,
) {
  final planScope = classifyPlanScope(
    plan.name,
    plan.locationCodes,
    fallback: plan.scope,
  );
  if (scope == PlanScope.global) return planScope == PlanScope.global;
  if (planScope != PlanScope.regional) return false;
  if (region == null) return true;

  final codes = plan.locationCodes.toSet();
  if (codes.isEmpty) return true;

  final overlap = codes.intersection(region.countryCodes.toSet()).length;
  return overlap > 0 && overlap / codes.length >= 0.45;
}

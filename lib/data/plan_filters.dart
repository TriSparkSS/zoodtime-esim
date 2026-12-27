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
  if (scope == PlanScope.local) return plans;

  final region = regionId == null
      ? null
      : regionalDestinations.where((item) => item.id == regionId).firstOrNull;

  return [
    for (final plan in plans)
      if (_matchesBrowseScope(plan, scope, region)) plan,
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

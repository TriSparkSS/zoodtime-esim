enum PlanScope { local, regional, global }

class Country {
  const Country({
    required this.id,
    required this.name,
    required this.flag,
    required this.region,
    required this.startingPrice,
    required this.networksAvailable,
    required this.imageUrl,
    this.isPopular = false,
    this.isRegional = false,
    this.isGlobal = false,
    this.scope = PlanScope.local,
  });

  final String id;
  final String name;
  final String flag;
  final String region;
  final double startingPrice;
  final int networksAvailable;
  final String imageUrl;
  final bool isPopular;
  final bool isRegional;
  final bool isGlobal;
  final PlanScope scope;

  String displayName(String localized) {
    return localized == id.toUpperCase() ? name : localized;
  }
}

class DataPlan {
  const DataPlan({
    required this.id,
    required this.countryId,
    required this.name,
    required this.dataGb,
    required this.validityDays,
    required this.price,
    required this.scope,
    this.badge,
    this.isRecommended = false,
    this.location = '',
    this.currency = 'USD',
    this.discountAmount = 0,
    this.discountPercentage = 0,
  });

  final String id;
  final String countryId;
  final String name;
  final double dataGb;
  final int validityDays;
  final double price;
  final PlanScope scope;
  final String? badge;
  final bool isRecommended;
  final String location;
  final String currency;
  final double discountAmount;
  final double discountPercentage;

  List<String> get locationCodes => location
      .split(',')
      .map((code) => code.trim().toLowerCase())
      .where((code) => code.isNotEmpty)
      .toList();

  DataPlan copyWith({bool? isRecommended}) {
    return DataPlan(
      id: id,
      countryId: countryId,
      name: name,
      dataGb: dataGb,
      validityDays: validityDays,
      price: price,
      scope: scope,
      badge: badge,
      isRecommended: isRecommended ?? this.isRecommended,
      location: location,
      currency: currency,
      discountAmount: discountAmount,
      discountPercentage: discountPercentage,
    );
  }
}

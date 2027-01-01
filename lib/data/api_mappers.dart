import '../models/country.dart';
import '../models/owned_esim.dart';
import '../models/user_profile.dart';
import 'country_catalog.dart';
import 'lpa_activation.dart';
import 'mock_countries.dart';
import 'plan_filters.dart';

String generateReferralCode(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  final token = parts.isEmpty
      ? 'USER'
      : parts.map((p) => p[0]).join().toUpperCase() +
          (parts.last.length > 2
              ? parts.last.substring(1, 3).toUpperCase()
              : parts.last.toUpperCase());
  return 'ESI-$token';
}

double parseMoney(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String initialsFrom(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'U';
  return parts.map((p) => p[0]).take(2).join().toUpperCase();
}

String secureUrl(String url) {
  if (url.startsWith('http://')) {
    return url.replaceFirst('http://', 'https://');
  }
  return url;
}

PromoBanner bannerFromApi(Map<String, dynamic> json) {
  return PromoBanner(
    id: json['id']?.toString() ?? '',
    titleKey: (json['title'] as String?)?.trim().isNotEmpty == true
        ? json['title'] as String
        : '',
    subtitleKey: (json['subtitle'] as String?) ?? '',
    imageUrl: json['image_url'] as String? ?? '',
    linkUrl: json['link_url'] as String? ?? '',
  );
}

UserProfile userFromApi(
  Map<String, dynamic> json, {
  UserProfile? previous,
}) {
  final name = (json['name'] as String?)?.trim().isNotEmpty == true
      ? json['name'] as String
      : previous?.name ?? 'Traveler';
  return UserProfile(
    id: json['id'] as String? ?? previous?.id ?? '',
    name: name,
    email: json['email'] as String? ?? previous?.email ?? '',
    phone: json['phone'] as String? ?? previous?.phone ?? '',
    cashbackBalance: json.containsKey('balance')
        ? parseMoney(json['balance'])
        : previous?.cashbackBalance ?? 0,
    bonusMb: json.containsKey('bonus_mb')
        ? parseInt(json['bonus_mb'])
        : previous?.bonusMb ?? 0,
    rewardsPoints: previous?.rewardsPoints ?? 0,
    rewardsTier: previous?.rewardsTier ?? 'Bronze',
    nextTierPoints: previous?.nextTierPoints ?? 500,
    avatarInitials: initialsFrom(name),
    referralCode: previous?.referralCode.isNotEmpty == true
        ? previous!.referralCode
        : generateReferralCode(name),
    referredBy: previous?.referredBy,
  );
}

WalletTransaction transactionFromApi(Map<String, dynamic> json) {
  final type = (json['type'] as String? ?? '').toLowerCase();
  final category = (json['category'] as String? ?? '')
      .replaceAll('_', ' ')
      .trim();
  final description = (json['description'] as String?)?.trim();
  final title = (description != null && description.isNotEmpty)
      ? description
      : (category.isNotEmpty
          ? '${category[0].toUpperCase()}${category.substring(1)}'
          : 'Wallet');
  return WalletTransaction(
    id: json['transaction_id'] as String? ??
        'txn-${DateTime.now().millisecondsSinceEpoch}',
    title: title,
    amount: parseMoney(json['amount']),
    timestamp: DateTime.tryParse(json['created_at'] as String? ?? '') ??
        DateTime.now(),
    isCredit: type != 'debit',
  );
}

Country countryFromApi(Map<String, dynamic> json) {
  final code = (json['code'] as String? ?? '').toLowerCase();
  final name = json['name'] as String? ?? code.toUpperCase();
  final image = secureUrl(json['image_url'] as String? ?? '');
  Country? mock;
  for (final country in mockCountries) {
    if (country.id == code) {
      mock = country;
      break;
    }
  }
  return Country(
    id: code.isEmpty ? name.toLowerCase() : code,
    name: name,
    flag: mock?.flag ?? '',
    region: mock?.region ?? '',
    startingPrice: mock?.startingPrice ?? 2.50,
    networksAvailable: mock?.networksAvailable ?? 2,
    imageUrl: image,
    isPopular: mock?.isPopular ?? true,
  );
}

double? parseDataAmount(String raw) {
  final match = RegExp(
    r'(\d+(?:\.\d+)?)\s*(GB|MB)',
    caseSensitive: false,
  ).firstMatch(raw);
  if (match == null) return null;
  final value = double.parse(match.group(1)!);
  return match.group(2)!.toUpperCase() == 'MB' ? value / 1024 : value;
}

({double gb, int days}) parsePlanMeta(
  String name,
  String? volume,
  int duration,
) {
  final gb = parseDataAmount(volume ?? '') ?? parseDataAmount(name) ?? 1;
  if (duration > 0) return (gb: gb, days: duration);
  final daysMatch = RegExp(
    r'(\d+)\s*Days',
    caseSensitive: false,
  ).firstMatch(name);
  if (daysMatch != null) {
    return (gb: gb, days: int.parse(daysMatch.group(1)!));
  }
  if (RegExp(r'/Day', caseSensitive: false).hasMatch(name)) {
    return (gb: gb, days: 1);
  }
  return (gb: gb, days: 7);
}

String countryNameFromCode(
  String id,
  String packageName, {
  bool singleCountry = false,
}) {
  for (final country in mockCountries) {
    if (country.id == id) return country.name;
  }
  // A multi-country package is better described by its own name.
  final catalogName = catalogCountryNames[id];
  if (singleCountry && catalogName != null) return catalogName;
  final cut = packageName.split(RegExp(r'\d')).first.trim();
  return cut.isEmpty ? id.toUpperCase() : cut;
}

List<DataPlan> packagesFromApi(List<dynamic> raw, String countryId) {
  final plans = [
    for (final item in raw)
      if (item is Map)
        _packageFromApi(Map<String, dynamic>.from(item), countryId),
  ];
  if (plans.isEmpty) return plans;
  var cheapest = plans.first.price;
  for (final plan in plans) {
    if (plan.price < cheapest) cheapest = plan.price;
  }
  return [
    for (final plan in plans)
      plan.copyWith(isRecommended: plan.price == cheapest),
  ];
}

DataPlan _packageFromApi(Map<String, dynamic> json, String countryId) {
  final name = json['name'] as String? ?? 'eSIM Plan';
  final meta = parsePlanMeta(
    name,
    json['data_volume'] as String?,
    parseInt(json['duration']),
  );
  final discount = parseMoney(json['discount_percentage']);
  final location = json['location'] as String? ?? countryId.toUpperCase();
  return DataPlan(
    id: json['package_code'] as String? ?? name,
    countryId: countryId,
    name: name,
    dataGb: meta.gb,
    validityDays: meta.days,
    price: parseMoney(json['list_price'] ?? json['price']),
    scope: classifyPlanScope(
      name,
      location
          .split(',')
          .map((code) => code.trim().toLowerCase())
          .where((code) => code.isNotEmpty)
          .toList(),
    ),
    badge: discount > 0 ? '${discount.toStringAsFixed(0)}% off' : null,
    location: location,
    currency: json['currency'] as String? ?? 'USD',
    discountAmount: parseMoney(json['discount_amount']),
    discountPercentage: discount,
  );
}

OwnedEsim orderFromApi(Map<String, dynamic> json) {
  final order = Map<String, dynamic>.from(json['order'] as Map? ?? json);
  final esim = Map<String, dynamic>.from(json['esim'] as Map? ?? {});
  final locations = (order['location'] as String? ?? '').split(',');
  final location = locations.first.trim();
  final countryId = location.toLowerCase();
  final name = order['package_name'] as String? ?? 'eSIM';
  final meta = parsePlanMeta(
    name,
    order['data_volume'] as String?,
    parseInt(order['duration']),
  );
  final statusRaw =
      (order['status'] as String? ?? esim['status'] as String? ?? '')
          .toLowerCase();
  final status = switch (statusRaw) {
    'active' || 'got_resource' => EsimStatus.active,
    'expired' || 'cancelled' || 'inactive' =>
      statusRaw == 'inactive' ? EsimStatus.inactive : EsimStatus.expired,
    _ => EsimStatus.active,
  };
  return OwnedEsim(
    id: order['id']?.toString() ??
        esim['service_id']?.toString() ??
        'order-${DateTime.now().millisecondsSinceEpoch}',
    countryId: countryId.isEmpty ? 'us' : countryId,
    countryName: countryNameFromCode(
      countryId,
      name,
      singleCountry: locations.length == 1,
    ),
    flag: '',
    planName: name,
    dataTotalGb: meta.gb,
    dataUsedGb: 0,
    daysRemaining: meta.days,
    status: status,
    activatedAt: DateTime.tryParse(order['created_at'] as String? ?? '') ??
        DateTime.now(),
    iccid: esim['iccid'] as String? ?? '',
    qrCodeUrl: secureUrl(esim['qr_code_url'] as String? ?? ''),
    activationUrl: secureUrl(esim['activation_url'] as String? ?? ''),
    activationCode: parseLpaActivation(esim, order) ?? '',
    packageCode: order['package_code'] as String? ?? '',
    locale: (order['locale'] as String? ??
            order['language'] as String? ??
            '')
        .toString(),
  );
}

PromoValidation promoFromApi(Map<String, dynamic> json) {
  return PromoValidation(
    valid: json['valid'] == true,
    bonusMb: parseInt(json['bonus_mb']),
    partnerName: json['partner_name'] as String? ?? '',
    reason: json['reason'] as String?,
  );
}

List<AppNotification> notificationsFromApi(dynamic data) {
  final raw = switch (data) {
    final List list => list,
    final Map map =>
      map['notifications'] ?? map['items'] ?? map['data'] ?? const [],
    _ => const [],
  };
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) _notificationFromApi(Map<String, dynamic>.from(item)),
  ];
}

AppNotification _notificationFromApi(Map<String, dynamic> json) {
  final title = json['title'] as String? ??
      json['subject'] as String? ??
      '';
  final body = json['body'] as String? ??
      json['message'] as String? ??
      json['content'] as String? ??
      json['description'] as String? ??
      '';
  return AppNotification(
    id: json['id']?.toString() ??
        'n-${title.hashCode}-${json['created_at']}',
    title: title,
    body: body,
    createdAt: DateTime.tryParse(
          json['created_at'] as String? ?? json['date'] as String? ?? '',
        ) ??
        DateTime.now(),
    read: json['read'] == true || json['is_read'] == true,
  );
}

enum EsimStatus { active, inactive, expired }

class OwnedEsim {
  const OwnedEsim({
    required this.id,
    required this.countryId,
    required this.countryName,
    required this.flag,
    required this.planName,
    required this.dataTotalGb,
    required this.dataUsedGb,
    required this.daysRemaining,
    required this.status,
    required this.activatedAt,
    this.autoRenew = false,
    this.iccid = '89014103211118510720',
    this.qrCodeUrl = '',
    this.activationUrl = '',
    this.activationCode = '',
    this.packageCode = '',
    this.locale = '',
  });

  final String id;
  final String countryId;
  final String countryName;
  final String flag;
  final String planName;
  final double dataTotalGb;
  final double dataUsedGb;
  final int daysRemaining;
  final EsimStatus status;
  final DateTime activatedAt;
  final bool autoRenew;
  final String iccid;
  final String qrCodeUrl;
  final String activationUrl;
  /// Raw GSMA LPA string, e.g. `LPA:1$smdp.example$matchingId`.
  final String activationCode;
  final String packageCode;
  final String locale;

  double get remainingGb =>
      (dataTotalGb - dataUsedGb).clamp(0.0, dataTotalGb).toDouble();
  double get usageRatio =>
      dataTotalGb == 0 ? 0.0 : (dataUsedGb / dataTotalGb).clamp(0.0, 1.0);

  bool get isCompleted =>
      status == EsimStatus.expired ||
      (status != EsimStatus.inactive && daysRemaining <= 0);

  OwnedEsim copyWith({
    double? dataTotalGb,
    double? dataUsedGb,
    bool? autoRenew,
    EsimStatus? status,
    String? iccid,
    String? qrCodeUrl,
    String? activationUrl,
    String? activationCode,
    String? locale,
  }) {
    return OwnedEsim(
      id: id,
      countryId: countryId,
      countryName: countryName,
      flag: flag,
      planName: planName,
      dataTotalGb: dataTotalGb ?? this.dataTotalGb,
      dataUsedGb: dataUsedGb ?? this.dataUsedGb,
      daysRemaining: daysRemaining,
      status: status ?? this.status,
      activatedAt: activatedAt,
      autoRenew: autoRenew ?? this.autoRenew,
      iccid: iccid ?? this.iccid,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      activationUrl: activationUrl ?? this.activationUrl,
      activationCode: activationCode ?? this.activationCode,
      packageCode: packageCode,
      locale: locale ?? this.locale,
    );
  }
}

class UsagePoint {
  const UsagePoint({required this.label, required this.gb});
  final String label;
  final double gb;
}

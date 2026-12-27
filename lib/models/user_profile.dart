class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.cashbackBalance,
    required this.rewardsPoints,
    required this.rewardsTier,
    required this.nextTierPoints,
    this.id = '',
    this.phone = '',
    this.bonusMb = 0,
    this.avatarInitials = 'AX',
    this.referralCode = 'ESI-ALEX',
    this.referredBy,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final double cashbackBalance;
  final int bonusMb;
  final int rewardsPoints;
  final String rewardsTier;
  final int nextTierPoints;
  final String avatarInitials;
  final String referralCode;
  final String? referredBy;

  double get tierProgress =>
      nextTierPoints == 0 ? 1 : (rewardsPoints / nextTierPoints).clamp(0.0, 1.0);

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    double? cashbackBalance,
    int? bonusMb,
    int? rewardsPoints,
    String? rewardsTier,
    int? nextTierPoints,
    String? avatarInitials,
    String? referralCode,
    String? referredBy,
    bool clearReferredBy = false,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      cashbackBalance: cashbackBalance ?? this.cashbackBalance,
      bonusMb: bonusMb ?? this.bonusMb,
      rewardsPoints: rewardsPoints ?? this.rewardsPoints,
      rewardsTier: rewardsTier ?? this.rewardsTier,
      nextTierPoints: nextTierPoints ?? this.nextTierPoints,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      referralCode: referralCode ?? this.referralCode,
      referredBy: clearReferredBy ? null : (referredBy ?? this.referredBy),
    );
  }
}

class ReferralRecord {
  const ReferralRecord({
    required this.id,
    required this.friendName,
    required this.timestamp,
    this.amount = 1,
    this.status = 'completed',
  });

  final String id;
  final String friendName;
  final DateTime timestamp;
  final double amount;
  final String status;
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.timestamp,
    required this.isCredit,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime timestamp;
  final bool isCredit;
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    this.isDefault = false,
  });

  final String id;
  final String brand;
  final String last4;
  final String expiry;
  final bool isDefault;
}

class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.titleKey,
    this.subtitleKey = '',
    this.colorA = 0xFF0B1F3A,
    this.colorB = 0xFF0D9488,
    this.icon = 'wifi',
    this.imageUrl = '',
    this.linkUrl = '',
  });

  final String id;
  final String titleKey;
  final String subtitleKey;
  final int colorA;
  final int colorB;
  final String icon;
  final String imageUrl;
  final String linkUrl;

  bool get hasImage => imageUrl.trim().isNotEmpty;
}

class RegionalBundle {
  const RegionalBundle({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.countries,
    required this.startingPrice,
    required this.flag,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final int countries;
  final double startingPrice;
  final String flag;
  final String imageUrl;
}

class FaqItem {
  const FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.body,
    required this.isMine,
    required this.timestamp,
  });

  final String id;
  final String body;
  final bool isMine;
  final DateTime timestamp;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
}

class PromoValidation {
  const PromoValidation({
    required this.valid,
    this.bonusMb = 0,
    this.partnerName = '',
    this.reason,
  });

  final bool valid;
  final int bonusMb;
  final String partnerName;
  final String? reason;
}

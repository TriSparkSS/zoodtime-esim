import '../models/owned_esim.dart';
import '../models/user_profile.dart';

const mockUser = UserProfile(
  name: 'Alex Morgan',
  email: 'alex.morgan@email.com',
  cashbackBalance: 3.00,
  rewardsPoints: 1840,
  rewardsTier: 'Silver',
  nextTierPoints: 2500,
  avatarInitials: 'AM',
  referralCode: 'ESI-ALEX',
);

final mockReferrals = <ReferralRecord>[
  ReferralRecord(
    id: 'r1',
    friendName: 'Jamie Chen',
    timestamp: DateTime.now().subtract(const Duration(days: 4)),
  ),
  ReferralRecord(
    id: 'r2',
    friendName: 'Sam Rivera',
    timestamp: DateTime.now().subtract(const Duration(days: 18)),
  ),
];

final mockOwnedEsims = <OwnedEsim>[
  OwnedEsim(
    id: 'esim-jp-1',
    countryId: 'jp',
    countryName: 'Japan',
    flag: '🇯🇵',
    planName: 'Explorer · 3 GB',
    dataTotalGb: 3,
    dataUsedGb: 1.2,
    daysRemaining: 11,
    status: EsimStatus.active,
    activatedAt: DateTime.now().subtract(const Duration(days: 4)),
    autoRenew: false,
  ),
  OwnedEsim(
    id: 'esim-eu-1',
    countryId: 'eu',
    countryName: 'Europe',
    flag: '🇪🇺',
    planName: 'Regional Plus · 10 GB',
    dataTotalGb: 10,
    dataUsedGb: 7.4,
    daysRemaining: 6,
    status: EsimStatus.active,
    activatedAt: DateTime.now().subtract(const Duration(days: 24)),
    autoRenew: true,
  ),
  OwnedEsim(
    id: 'esim-th-1',
    countryId: 'th',
    countryName: 'Thailand',
    flag: '🇹🇭',
    planName: 'Starter · 1 GB',
    dataTotalGb: 1,
    dataUsedGb: 1,
    daysRemaining: 0,
    status: EsimStatus.expired,
    activatedAt: DateTime.now().subtract(const Duration(days: 40)),
  ),
];

final mockWalletTransactions = <WalletTransaction>[
  WalletTransaction(
    id: 'w1',
    title: 'Cashback · Japan',
    amount: 0.55,
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    isCredit: true,
  ),
  WalletTransaction(
    id: 'w2',
    title: 'Applied to order · Europe',
    amount: 3.00,
    timestamp: DateTime.now().subtract(const Duration(days: 5)),
    isCredit: false,
  ),
  WalletTransaction(
    id: 'w3',
    title: 'Referral bonus · Jamie',
    amount: 1.00,
    timestamp: DateTime.now().subtract(const Duration(days: 12)),
    isCredit: true,
  ),
  WalletTransaction(
    id: 'w4',
    title: 'Cashback · Thailand',
    amount: 0.29,
    timestamp: DateTime.now().subtract(const Duration(days: 20)),
    isCredit: true,
  ),
];

const mockPaymentMethods = <PaymentMethod>[
  PaymentMethod(
    id: 'pm1',
    brand: 'Visa',
    last4: '4242',
    expiry: '09/28',
    isDefault: true,
  ),
  PaymentMethod(
    id: 'pm2',
    brand: 'Mastercard',
    last4: '8888',
    expiry: '01/27',
  ),
];

/// The texts are keys, see `AppLocalizations.supportMessage`.
final mockSupportMessages = <SupportMessage>[
  SupportMessage(
    id: 's1',
    body: 'supportDemoGreeting',
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
  ),
  SupportMessage(
    id: 's2',
    body: 'supportDemoQuestion',
    isMine: true,
    timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
  ),
  SupportMessage(
    id: 's3',
    body: 'supportDemoAnswer',
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
  ),
];

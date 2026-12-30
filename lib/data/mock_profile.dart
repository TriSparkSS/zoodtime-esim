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

final mockUsageHistory = <UsagePoint>[
  const UsagePoint(label: 'Mon', gb: 0.2),
  const UsagePoint(label: 'Tue', gb: 0.45),
  const UsagePoint(label: 'Wed', gb: 0.15),
  const UsagePoint(label: 'Thu', gb: 0.6),
  const UsagePoint(label: 'Fri', gb: 0.35),
  const UsagePoint(label: 'Sat', gb: 0.8),
  const UsagePoint(label: 'Sun', gb: 0.25),
];

final mockWalletTransactions = <WalletTransaction>[
  WalletTransaction(
    id: 'w1',
    title: 'Cashback · Japan Explorer',
    amount: 0.55,
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    isCredit: true,
  ),
  WalletTransaction(
    id: 'w2',
    title: 'Applied to Europe plan',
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
    title: 'Cashback · Thailand Starter',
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

const mockFaqs = <FaqItem>[
  FaqItem(
    question: 'Which devices support eSIM?',
    answer:
        'Most iPhones from XS onward, Google Pixel 3+, Samsung Galaxy S20+, '
        'and many recent flagships. Dial *#06#: if you see an EID, your phone has eSIM. '
        'The in-app check finds eSIM hardware but cannot detect a carrier '
        'lock, may be wrong for iPhones from mainland China, and does not '
        'guarantee that a specific eSIM can be installed.',
  ),
  FaqItem(
    question: 'How does eSIM installation work?',
    answer:
        'After purchase, scan the QR code in Settings → Cellular → Add eSIM, '
        'or enter the SM-DP+ address and activation code manually.',
  ),
  FaqItem(
    question: 'When does my plan start?',
    answer:
        'Validity typically begins when the eSIM first connects to a supported '
        'network in the destination country — not at purchase time.',
  ),
  FaqItem(
    question: 'What is your refund policy?',
    answer:
        'Unused eSIMs that have never been installed can be refunded within '
        '30 days. Partially used or activated plans are non-refundable.',
  ),
  FaqItem(
    question: 'Can I top up an existing eSIM?',
    answer:
        'Yes. Open My eSIMs, select the plan, and tap Top Up to add more data '
        'without installing a new profile.',
  ),
];

final mockSupportMessages = <SupportMessage>[
  SupportMessage(
    id: 's1',
    body: 'Hi Alex! How can we help you today?',
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
  ),
  SupportMessage(
    id: 's2',
    body: 'I need help installing my Japan eSIM on iPhone.',
    isMine: true,
    timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
  ),
  SupportMessage(
    id: 's3',
    body:
        'Sure — go to Settings → Cellular → Add eSIM, then scan the QR from '
        'the Install screen. Want me to walk you through it step by step?',
    isMine: false,
    timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
  ),
];

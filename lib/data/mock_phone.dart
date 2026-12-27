import '../models/phone_models.dart';

final mockAvailableNumbers = <VoipNumber>[
  const VoipNumber(
    number: '+12125550134',
    countryCode: 'US',
    countryName: 'United States',
    flag: '🇺🇸',
    monthlyPrice: 2.99,
    callCredit: 5.00,
  ),
  const VoipNumber(
    number: '+14155550288',
    countryCode: 'US',
    countryName: 'United States',
    flag: '🇺🇸',
    monthlyPrice: 2.99,
    callCredit: 5.00,
  ),
  const VoipNumber(
    number: '+447911123456',
    countryCode: 'GB',
    countryName: 'United Kingdom',
    flag: '🇬🇧',
    monthlyPrice: 3.49,
    callCredit: 5.00,
  ),
  const VoipNumber(
    number: '+33123456789',
    countryCode: 'FR',
    countryName: 'France',
    flag: '🇫🇷',
    monthlyPrice: 3.29,
    callCredit: 5.00,
  ),
];

final mockCallLog = <CallLogEntry>[
  CallLogEntry(
    id: 'c1',
    contactName: 'Sarah Chen',
    number: '+14155550101',
    direction: CallDirection.outbound,
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    duration: const Duration(minutes: 4, seconds: 22),
  ),
  CallLogEntry(
    id: 'c2',
    contactName: 'Hotel Concierge',
    number: '+81312345678',
    direction: CallDirection.inbound,
    timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    duration: const Duration(minutes: 1, seconds: 8),
  ),
  CallLogEntry(
    id: 'c3',
    contactName: 'Mom',
    number: '+919876543210',
    direction: CallDirection.missed,
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    duration: Duration.zero,
  ),
  CallLogEntry(
    id: 'c4',
    contactName: 'Alex Rivera',
    number: '+447700900123',
    direction: CallDirection.outbound,
    timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    duration: const Duration(minutes: 12, seconds: 45),
  ),
  CallLogEntry(
    id: 'c5',
    contactName: 'Uber Support',
    number: '+18005550199',
    direction: CallDirection.inbound,
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    duration: const Duration(minutes: 3, seconds: 10),
  ),
];

final mockSmsThreads = <SmsThread>[
  SmsThread(
    id: 't1',
    contactName: 'Sarah Chen',
    number: '+14155550101',
    lastMessage: 'Landing at 6 — see you at arrivals!',
    timestamp: DateTime.now().subtract(const Duration(minutes: 40)),
    unread: 2,
    messages: [
      SmsMessage(
        id: 'm1',
        body: 'Hey! Flight on time?',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isMine: true,
      ),
      SmsMessage(
        id: 'm2',
        body: 'Yes, just boarded ✈️',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
        isMine: false,
      ),
      SmsMessage(
        id: 'm3',
        body: 'Landing at 6 — see you at arrivals!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 40)),
        isMine: false,
      ),
    ],
  ),
  SmsThread(
    id: 't2',
    contactName: 'eSIMo',
    number: 'ESIIMO',
    lastMessage: 'Your Japan eSIM is ready to install.',
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    unread: 0,
    messages: [
      SmsMessage(
        id: 'm4',
        body: 'Welcome to eSIMo! Your Japan eSIM is ready to install.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isMine: false,
      ),
    ],
  ),
  SmsThread(
    id: 't3',
    contactName: 'Airbnb Host',
    number: '+818012345678',
    lastMessage: 'Door code is 4829. Enjoy Tokyo!',
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    unread: 0,
    messages: [
      SmsMessage(
        id: 'm5',
        body: 'Hi, what time will you arrive?',
        timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 2)),
        isMine: true,
      ),
      SmsMessage(
        id: 'm6',
        body: 'Door code is 4829. Enjoy Tokyo!',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isMine: false,
      ),
    ],
  ),
];

const mockContacts = <Contact>[
  Contact(id: 'ct1', name: 'Alex Rivera', number: '+447700900123'),
  Contact(id: 'ct2', name: 'Hotel Concierge', number: '+81312345678'),
  Contact(id: 'ct3', name: 'Mom', number: '+919876543210'),
  Contact(id: 'ct4', name: 'Sarah Chen', number: '+14155550101'),
  Contact(id: 'ct5', name: 'Tom Watanabe', number: '+819012345678'),
];

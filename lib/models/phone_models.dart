enum CallDirection { inbound, outbound, missed }

class VoipNumber {
  const VoipNumber({
    required this.number,
    required this.countryCode,
    required this.countryName,
    required this.flag,
    required this.monthlyPrice,
    required this.callCredit,
  });

  final String number;
  final String countryCode;
  final String countryName;
  final String flag;
  final double monthlyPrice;
  final double callCredit;

  VoipNumber copyWith({double? callCredit}) {
    return VoipNumber(
      number: number,
      countryCode: countryCode,
      countryName: countryName,
      flag: flag,
      monthlyPrice: monthlyPrice,
      callCredit: callCredit ?? this.callCredit,
    );
  }
}

class CallLogEntry {
  const CallLogEntry({
    required this.id,
    required this.contactName,
    required this.number,
    required this.direction,
    required this.timestamp,
    required this.duration,
  });

  final String id;
  final String contactName;
  final String number;
  final CallDirection direction;
  final DateTime timestamp;
  final Duration duration;
}

class SmsThread {
  const SmsThread({
    required this.id,
    required this.contactName,
    required this.number,
    required this.lastMessage,
    required this.timestamp,
    required this.unread,
    required this.messages,
  });

  final String id;
  final String contactName;
  final String number;
  final String lastMessage;
  final DateTime timestamp;
  final int unread;
  final List<SmsMessage> messages;
}

class SmsMessage {
  const SmsMessage({
    required this.id,
    required this.body,
    required this.timestamp,
    required this.isMine,
  });

  final String id;
  final String body;
  final DateTime timestamp;
  final bool isMine;
}

class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.number,
  });

  final String id;
  final String name;
  final String number;
}

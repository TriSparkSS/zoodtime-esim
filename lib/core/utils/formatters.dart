import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  static final _shortDate = DateFormat('MMM d, yyyy');
  static final _time = DateFormat('h:mm a');
  static final _dateTime = DateFormat('MMM d · h:mm a');

  static String money(num value) => _currency.format(value);

  static String dataAmount(double gb) {
    if (gb < 1) {
      final mb = (gb * 1024).round();
      return '$mb MB';
    }
    if (gb == gb.roundToDouble()) {
      return '${gb.toInt()} GB';
    }
    return '${gb.toStringAsFixed(1)} GB';
  }

  static String days(int days) => days == 1 ? '1 day' : '$days days';

  static String shortDate(DateTime dt) => _shortDate.format(dt);

  static String time(DateTime dt) => _time.format(dt);

  static String dateTime(DateTime dt) => _dateTime.format(dt);

  static String duration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    if (m == 0) return '${s}s';
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  static String phonePretty(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final last10 = digits.substring(digits.length - 10);
      return '+${digits.substring(0, digits.length - 10)} '
          '(${last10.substring(0, 3)}) ${last10.substring(3, 6)}-${last10.substring(6)}';
    }
    return raw;
  }
}

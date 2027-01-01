import 'package:intl/intl.dart';

/// Formatting that is the same in every language. Dates, days and durations are
/// in `AppLocalizations`.
abstract final class Formatters {
  static final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  /// Keeps an amount in one piece inside right-to-left text. Without these
  /// invisible marks, Arabic shows "10 GB · 30" as "30 10 · GB".
  static String _isolate(String text) => '\u2066$text\u2069';

  static String money(num value) => _isolate(_currency.format(value));

  static String dataAmount(double gb) {
    if (gb < 1) {
      final mb = (gb * 1024).round();
      return _isolate('$mb\u00A0MB');
    }
    if (gb == gb.roundToDouble()) {
      return _isolate('${gb.toInt()}\u00A0GB');
    }
    return _isolate('${gb.toStringAsFixed(1)}\u00A0GB');
  }

  static String phonePretty(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final last10 = digits.substring(digits.length - 10);
      return _isolate(
        '+${digits.substring(0, digits.length - 10)} '
        '(${last10.substring(0, 3)}) ${last10.substring(3, 6)}-${last10.substring(6)}',
      );
    }
    return _isolate(raw);
  }
}

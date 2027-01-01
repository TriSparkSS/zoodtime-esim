import '../../l10n/app_localizations.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.errors,
    this.localized,
  });

  /// Text from the server, already in the app language when the server has it.
  /// For errors raised in the app this is English and meant for logs.
  final String message;

  /// Text for the user when the error was raised in the app.
  final String Function(AppLocalizations l10n)? localized;
  final int? statusCode;
  final dynamic errors;

  /// Text to show to the user.
  String messageFor(AppLocalizations l10n) {
    final parsed = _firstError(errors);
    if (parsed != null && parsed.isNotEmpty) return parsed;
    final localized = this.localized;
    if (localized != null) return localized(l10n);
    return message.isNotEmpty ? message : l10n.somethingWentWrong;
  }

  /// English text for logs. Use [messageFor] on screen.
  String get _logMessage {
    final parsed = _firstError(errors);
    if (parsed != null && parsed.isNotEmpty) return parsed;
    return message.isNotEmpty ? message : 'Something went wrong.';
  }

  static String? _firstError(dynamic errors) {
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value is String && value.isNotEmpty) return value;
      }
    }
    if (errors is List && errors.isNotEmpty) {
      return errors.first.toString();
    }
    if (errors is String && errors.isNotEmpty) return errors;
    return null;
  }

  @override
  String toString() => _logMessage;
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final dynamic errors;

  String get displayMessage {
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
  String toString() => displayMessage;
}

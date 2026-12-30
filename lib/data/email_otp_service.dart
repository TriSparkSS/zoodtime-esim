import 'package:email_otp/email_otp.dart';
import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';

/// Sends and verifies email codes through Brevo SMTP.
///
/// The login, key and sender come from smtp.local.json, which is not in Git:
/// `flutter run --dart-define-from-file=smtp.local.json`
///
/// Values passed this way are still inside the built app and can be extracted
/// from it. Before a public release, send and check codes on the server.
class EmailOtpService {
  EmailOtpService._();

  static const appName = 'Zoodtime';
  static const _host = 'smtp-relay.brevo.com';
  static const _login = String.fromEnvironment('SMTP_LOGIN');
  static const _key = String.fromEnvironment('SMTP_KEY');
  static const _sender = String.fromEnvironment('SMTP_SENDER');

  static const _ttl = Duration(minutes: 5);
  static const _maxAttempts = 5;
  static final _emailPattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$",
  );

  static bool _configured = false;
  static DateTime? _sentAt;
  static int _attempts = 0;

  static void _configure() {
    if (_configured) return;
    EmailOTP.config(
      appName: appName,
      appEmail: _sender,
      otpType: OTPType.numeric,
      otpLength: 6,
      expiry: _ttl.inMilliseconds,
      emailTheme: EmailTheme.v6,
    );
    EmailOTP.setSMTP(
      host: _host,
      emailPort: EmailPort.port587,
      secureType: SecureType.tls,
      username: _login,
      password: _key,
    );
    _configured = true;
  }

  static Future<void> send(String email) async {
    final trimmed = email.trim();
    if (!_emailPattern.hasMatch(trimmed)) {
      throw const ApiException('Enter a valid email address.');
    }
    if (_login.isEmpty || _key.isEmpty || _sender.isEmpty) {
      debugPrint(
        'EMAIL OTP: SMTP settings are missing. Fill in smtp.local.json and run '
        'with --dart-define-from-file=smtp.local.json',
      );
      throw const ApiException('Could not send the verification code.');
    }

    _configure();
    var sent = false;
    try {
      sent = await EmailOTP.sendOTP(email: trimmed);
      if (!sent && kDebugMode) {
        debugPrint('EMAIL OTP FAILED: ${EmailOTP.lastError}');
      }
    } catch (error) {
      if (kDebugMode) debugPrint('EMAIL OTP FAILED: $error');
    }
    if (!sent) {
      throw const ApiException('Could not send the verification code.');
    }
    _sentAt = DateTime.now();
    _attempts = 0;
  }

  static Future<void> resend(String email) => send(email);

  static Future<void> verify(String otp) async {
    final sentAt = _sentAt;
    if (sentAt == null) {
      throw const ApiException('Request a new verification code.');
    }
    if (DateTime.now().difference(sentAt) > _ttl) {
      throw const ApiException('This code has expired. Request a new one.');
    }
    if (_attempts >= _maxAttempts) {
      throw const ApiException('Too many attempts. Request a new code.');
    }
    _attempts++;
    if (!EmailOTP.verifyOTP(otp: otp.trim())) {
      throw const ApiException('Invalid verification code.');
    }
  }
}

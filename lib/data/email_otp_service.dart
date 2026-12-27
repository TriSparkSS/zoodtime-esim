import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../core/network/api_exception.dart';

/// Sends and verifies email OTPs over HTTPS. No SMTP setup is required.
class EmailOtpService {
  EmailOtpService._();

  static const appName = 'Zoodtime';
  static const _ttl = Duration(minutes: 5);
  static final _emailPattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$",
  );

  static String _email = '';
  static String _hashed = '';
  static String _salt = '';
  static DateTime? _sentAt;

  static Future<void> send(String email) async {
    final trimmed = email.trim();
    if (!_emailPattern.hasMatch(trimmed)) {
      throw const ApiException('Enter a valid email address.');
    }

    final otp = _newOtp();
    final salt = _newSalt();
    try {
      final uri = Uri(
        scheme: 'https',
        host: 'flowform.to',
        path: '/$trimmed',
      );
      final response = await http.post(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': appName,
          'email': trimmed,
          'message':
              'Please use this OTP to verify your email for the $appName, '
              'do not share this code to anyone: $otp',
          '_subject': 'Your $appName verification code',
          '_gotcha': '',
        }),
      );
      final decoded = jsonDecode(response.body);
      final ok =
          response.statusCode == 200 &&
          decoded is Map &&
          decoded['success'] == true;
      if (!ok) {
        throw const ApiException('Could not send the verification code.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Could not send the verification code.');
    }

    _email = trimmed;
    _salt = salt;
    _hashed = sha256.convert(utf8.encode('$trimmed:$otp:$salt')).toString();
    _sentAt = DateTime.now();
  }

  static Future<void> resend(String email) => send(email);

  static Future<void> verify(String otp) async {
    if (_email.isEmpty || _sentAt == null || _hashed.isEmpty) {
      throw const ApiException('Request a new verification code.');
    }
    if (DateTime.now().difference(_sentAt!) > _ttl) {
      throw const ApiException('This code has expired. Request a new one.');
    }
    final hashed = sha256
        .convert(utf8.encode('$_email:${otp.trim()}:$_salt'))
        .toString();
    if (hashed != _hashed) {
      throw const ApiException('Invalid verification code.');
    }
  }

  static String _newOtp() {
    return Random.secure().nextInt(1000000).toString().padLeft(6, '0');
  }

  static String _newSalt() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

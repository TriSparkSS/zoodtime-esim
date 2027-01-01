import 'dart:convert';

import 'package:esimnew/core/network/api_client.dart';
import 'package:esimnew/core/network/api_exception.dart';
import 'package:esimnew/data/session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late http.Request request;

  ApiClient clientReturning(Map<String, Object?> body, {int status = 200}) {
    return ApiClient(
      session: SessionStore(),
      langCode: () => 'en',
      httpClient: MockClient((r) async {
        request = r;
        return http.Response(jsonEncode(body), status);
      }),
    );
  }

  setUp(() => SharedPreferences.setMockInitialValues({'device_id': 'dev-1'}));

  test('verifies the email code on the server', () async {
    final api = clientReturning({
      'success': true,
      'data': {
        'token': 'test-token',
        'is_new_user': true,
        'user': {'id': '1', 'name': 'User', 'email': 'user@example.com'},
      },
    });

    final result = await api.verifyEmailOtp(
      email: 'user@example.com',
      code: '123456',
      name: 'user',
      referralCode: 'ABCD',
    );

    expect(request.url.path, '/api/user/auth/email/verify-otp');
    expect(jsonDecode(request.body), {
      'email': 'user@example.com',
      'code': '123456',
      'name': 'user',
      'referral_code': 'ABCD',
      'device_id': 'dev-1',
    });
    expect(result.token, 'test-token');
    expect(result.isNewUser, isTrue);
  });

  test('a rejected code is an error', () {
    final api = clientReturning({
      'success': false,
      'message': 'Invalid code.',
    }, status: 422);

    expect(
      api.verifyEmailOtp(email: 'user@example.com', code: '0', name: 'user'),
      throwsA(isA<ApiException>()),
    );
  });

  test('instructions are sorted', () async {
    final api = clientReturning({
      'success': true,
      'data': {
        'instructions': [
          {'title': 'Second', 'video_url': 'https://youtu.be/b', 'sort_order': 2},
          {'title': 'First', 'description': null, 'sort_order': 1},
        ],
      },
    });

    final items = await api.instructions();

    expect(items.map((i) => i.title), ['First', 'Second']);
    expect(items.first.description, '');
    expect(items.first.videoUrl, '');
  });
}

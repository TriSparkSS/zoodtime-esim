import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/api_mappers.dart';
import '../../data/session_store.dart';
import '../../models/country.dart';
import '../../models/instruction.dart';
import '../../models/owned_esim.dart';
import '../../models/user_profile.dart';
import '../payments/top_up.dart';
import 'api_config.dart';
import 'api_exception.dart';

class AuthPayload {
  const AuthPayload({
    required this.token,
    required this.user,
    this.bonusMb = 0,
    this.isNewUser = false,
  });

  final String token;
  final UserProfile user;
  final int bonusMb;
  final bool isNewUser;
}

class WalletSnapshot {
  const WalletSnapshot({
    required this.balance,
    required this.currency,
    required this.transactions,
  });

  final double balance;
  final String currency;
  final List<WalletTransaction> transactions;
}

class ApiClient {
  ApiClient({
    required this.session,
    required this.langCode,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final SessionStore session;
  final String Function() langCode;
  final http.Client _http;

  Future<AuthPayload> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String referralCode = '',
  }) async {
    final data = await _send(
      'POST',
      '/api/user/register',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': password,
        'referral_code': referralCode,
        'device_id': await session.deviceId(),
      },
    );
    return _authFrom(data);
  }

  Future<AuthPayload> login({
    required String email,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/api/user/login',
      body: {
        'email': email,
        'password': password,
      },
    );
    return _authFrom(data);
  }

  /// Asks the server to email a login code.
  Future<void> sendEmailOtp(String email) async {
    await _send(
      'POST',
      '/api/user/auth/email/send-otp',
      body: {'email': email},
    );
  }

  /// Checks the emailed code and signs the user in.
  Future<AuthPayload> verifyEmailOtp({
    required String email,
    required String code,
    required String name,
    String referralCode = '',
  }) async {
    final data = await _send(
      'POST',
      '/api/user/auth/email/verify-otp',
      body: {
        'email': email,
        'code': code,
        'name': name,
        'referral_code': referralCode,
        'device_id': await session.deviceId(),
      },
    );
    return _authFrom(data);
  }

  Future<AuthPayload> socialLogin({
    required String idToken,
    required String provider,
    required String name,
    String referralCode = '',
  }) async {
    final data = await _send(
      'POST',
      '/api/user/auth/social',
      body: {
        'id_token': idToken,
        'provider': provider,
        'name': name,
        'referral_code': referralCode,
        'device_id': await session.deviceId(),
      },
    );
    return _authFrom(data);
  }

  Future<UserProfile> profile() async {
    final data = await _send('GET', '/api/user/profile');
    return userFromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<UserProfile> updateProfile({
    required String name,
    required String email,
    String phone = '',
    UserProfile? previous,
  }) async {
    final data = await _send(
      'PUT',
      '/api/user/profile',
      body: {
        'name': name,
        'email': email,
        if (phone.trim().isNotEmpty) 'phone': phone,
      },
    );
    final map = data is Map
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{
            'name': name,
            'email': email,
            'phone': phone,
          };
    final userJson = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : map;
    return userFromApi(userJson, previous: previous);
  }

  Future<List<PromoBanner>> banners() async {
    final data = await _send('GET', '/api/user/banners');
    final raw = data is Map ? data['banners'] : data;
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) bannerFromApi(Map<String, dynamic>.from(item)),
    ];
  }

  Future<WalletSnapshot> wallet() async {
    final data = await _send('GET', '/api/user/wallet');
    return _walletFrom(Map<String, dynamic>.from(data as Map));
  }

  Future<WalletSnapshot> updateWallet({
    required String direction,
    required double amount,
  }) async {
    final data = await _send(
      'POST',
      '/api/user/wallet',
      body: {
        'direction': direction,
        'amount': amount,
      },
    );
    final map = Map<String, dynamic>.from(data as Map);
    final tx = map['transaction'];
    return WalletSnapshot(
      balance: parseMoney(map['balance']),
      currency: map['currency'] as String? ?? 'USD',
      transactions: [
        if (tx is Map) transactionFromApi(Map<String, dynamic>.from(tx)),
      ],
    );
  }

  /// Starts a wallet top-up. Nothing is added to the wallet until the server
  /// has the payment confirmed by Paysera.
  Future<TopUp> createTopUp(double amount) async {
    final data = await _send(
      'POST',
      '/api/user/wallet/top-ups',
      body: {
        'amount': amount.toStringAsFixed(2),
        'language': langCode(),
      },
    );
    return TopUp.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<TopUp> topUp(String id) async {
    final data = await _send('GET', '/api/user/wallet/top-ups/$id');
    return TopUp.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<void> logout() async {
    try {
      await _send('POST', '/api/user/logout');
    } on ApiException {
      // Token may already be invalid; local logout still proceeds.
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _send('DELETE', '/api/user/account');
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        await _send('DELETE', '/api/user/profile');
        return;
      }
      rethrow;
    }
  }

  Future<List<Country>> countries() async {
    final data = await _send('GET', '/api/user/esim/countries');
    final raw = data is Map ? data['countries'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => countryFromApi(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<DataPlan>> packages(String countryCode) async {
    final data = await _send(
      'GET',
      '/api/user/esim/packages',
      query: {'country': countryCode.toUpperCase()},
    );
    final raw = data is Map ? data['packages'] : null;
    if (raw is! List) return const [];
    return packagesFromApi(raw, countryCode.toLowerCase());
  }

  Future<OwnedEsim?> createOrder(String packageCode) async {
    final data = await _send(
      'POST',
      '/api/user/esim/orders',
      body: {'package_code': packageCode},
    );
    if (data is Map) {
      return orderFromApi(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<List<OwnedEsim>> orders() async {
    final data = await _send('GET', '/api/user/esim/orders');
    final raw = data is Map ? data['orders'] : data;
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) orderFromApi(Map<String, dynamic>.from(item)),
    ];
  }

  Future<PromoValidation> validatePromo({
    required String code,
    required String email,
  }) async {
    final data = await _send(
      'POST',
      '/api/promo/validate',
      body: {
        'code': code,
        'email': email,
      },
    );
    return promoFromApi(Map<String, dynamic>.from(data as Map? ?? {}));
  }

  Future<List<Instruction>> instructions() async {
    final data = await _send('GET', '/api/user/instructions');
    final raw = data is Map ? data['instructions'] : data;
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) Instruction.fromApi(Map<String, dynamic>.from(item)),
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<List<AppNotification>> notifications() async {
    final data = await _send('GET', '/api/user/notifications');
    return notificationsFromApi(data);
  }

  Future<void> markNotificationsRead() async {
    try {
      await _send('POST', '/api/user/notifications/read-all');
    } on ApiException {
      // Opening the list still works if this request fails.
    }
  }

  AuthPayload _authFrom(dynamic data) {
    final map = Map<String, dynamic>.from(data as Map);
    final userJson = Map<String, dynamic>.from(map['user'] as Map? ?? map);
    final bonus = parseInt(map['bonus_mb'] ?? userJson['bonus_mb']);
    if (!userJson.containsKey('bonus_mb')) {
      userJson['bonus_mb'] = bonus;
    }
    return AuthPayload(
      token: map['token'] as String? ?? '',
      user: userFromApi(userJson),
      bonusMb: bonus,
      isNewUser: map['is_new_user'] == true,
    );
  }

  WalletSnapshot _walletFrom(Map<String, dynamic> map) {
    final txs = map['transactions'];
    return WalletSnapshot(
      balance: parseMoney(map['balance']),
      currency: map['currency'] as String? ?? 'USD',
      transactions: [
        if (txs is List)
          for (final item in txs)
            if (item is Map)
              transactionFromApi(Map<String, dynamic>.from(item)),
      ],
    );
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final lang = langCode();
    final uri = Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: {
        'lang': lang,
        ...?query,
      },
    );
    final token = await session.readToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      'Accept-Language': lang,
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    late http.Response response;
    try {
      if (method == 'POST') {
        response = await _http.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      } else if (method == 'PUT') {
        response = await _http.put(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      } else if (method == 'DELETE') {
        response = await _http.delete(uri, headers: headers);
      } else {
        response = await _http.get(uri, headers: headers);
      }
    } catch (_) {
      throw ApiException(
        'Unable to reach the server.',
        localized: (l10n) => l10n.errorNoConnection,
      );
    }

    Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(response.body);
      json = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};
    } catch (_) {
      throw ApiException(
        'Unexpected server response.',
        statusCode: response.statusCode,
        localized: (l10n) => l10n.errorUnexpectedResponse,
      );
    }

    if (response.statusCode >= 400 || json['success'] == false) {
      final message = json['message'] as String? ?? '';
      throw ApiException(
        message.isEmpty ? 'Request failed.' : message,
        statusCode: response.statusCode,
        errors: json['errors'],
        localized: message.isEmpty ? (l10n) => l10n.somethingWentWrong : null,
      );
    }

    return json['data'];
  }
}

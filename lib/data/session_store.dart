import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SessionStore {
  static const _tokenKey = 'auth_token';
  static const _deviceKey = 'device_id';
  static const _lastProviderKey = 'last_auth_provider';
  static const _languageKey = 'app_language';
  static const _shareFabXKey = 'share_fab_x';
  static const _shareFabYKey = 'share_fab_y';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> readToken() async {
    try {
      return (await _prefs).getString(_tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      await (await _prefs).setString(_tokenKey, token);
    } catch (_) {}
  }

  Future<void> clearToken() async {
    try {
      await (await _prefs).remove(_tokenKey);
    } catch (_) {}
  }

  /// Code of the chosen app language, or null if none was chosen yet.
  Future<String?> readLanguage() async {
    try {
      return (await _prefs).getString(_languageKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLanguage(String code) async {
    try {
      await (await _prefs).setString(_languageKey, code);
    } catch (_) {}
  }

  String _promoKey(String email) =>
      'promo_used_${email.trim().toLowerCase()}';

  Future<bool> isPromoUsed(String email) async {
    if (email.trim().isEmpty) return false;
    try {
      return (await _prefs).getBool(_promoKey(email)) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> markPromoUsed(String email) async {
    if (email.trim().isEmpty) return;
    try {
      await (await _prefs).setBool(_promoKey(email), true);
    } catch (_) {}
  }

  Future<Offset?> readShareFabOffset() async {
    try {
      final prefs = await _prefs;
      final x = prefs.getDouble(_shareFabXKey);
      final y = prefs.getDouble(_shareFabYKey);
      if (x == null || y == null) return null;
      return Offset(x, y);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveShareFabOffset(Offset offset) async {
    try {
      final prefs = await _prefs;
      await prefs.setDouble(_shareFabXKey, offset.dx);
      await prefs.setDouble(_shareFabYKey, offset.dy);
    } catch (_) {}
  }

  Future<String?> readLastProvider() async {
    try {
      return (await _prefs).getString(_lastProviderKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastProvider(String provider) async {
    if (provider.trim().isEmpty) return;
    try {
      await (await _prefs).setString(_lastProviderKey, provider);
    } catch (_) {}
  }

  Future<String> deviceId() async {
    try {
      final prefs = await _prefs;
      final existing = prefs.getString(_deviceKey);
      if (existing != null && existing.isNotEmpty) return existing;
      final created = const Uuid().v4();
      await prefs.setString(_deviceKey, created);
      return created;
    } catch (_) {
      return const Uuid().v4();
    }
  }
}

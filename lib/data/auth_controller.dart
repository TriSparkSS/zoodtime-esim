import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import 'firebase_auth_support.dart';
import 'mock_profile.dart';
import 'session_store.dart';

class AuthState {
  const AuthState({
    this.isReady = false,
    this.isAuthenticated = false,
    this.isGuest = false,
    this.token,
    this.user = mockUser,
    this.busy = false,
    this.promoUsed = false,
    this.lastProvider,
  });

  final bool isReady;
  final bool isAuthenticated;
  final bool isGuest;
  final String? token;
  final UserProfile user;
  final bool busy;
  final bool promoUsed;
  final String? lastProvider;

  bool get hasToken => token != null && token!.isNotEmpty;

  AuthState copyWith({
    bool? isReady,
    bool? isAuthenticated,
    bool? isGuest,
    String? token,
    UserProfile? user,
    bool? busy,
    bool? promoUsed,
    String? lastProvider,
    bool clearToken = false,
  }) {
    return AuthState(
      isReady: isReady ?? this.isReady,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      token: clearToken ? null : (token ?? this.token),
      user: user ?? this.user,
      busy: busy ?? this.busy,
      promoUsed: promoUsed ?? this.promoUsed,
      lastProvider: lastProvider ?? this.lastProvider,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState()) {
    restore();
  }

  final Ref _ref;

  SessionStore get _session => _ref.read(sessionStoreProvider);
  ApiClient get _api => _ref.read(apiClientProvider);

  Future<void> restore() async {
    try {
      final lastProvider = await _session.readLastProvider();
      final token = await _session.readToken();
      if (token != null && token.isNotEmpty) {
        state = state.copyWith(
          isReady: true,
          isAuthenticated: true,
          isGuest: false,
          token: token,
          lastProvider: lastProvider,
        );
        try {
          final user = await _api.profile();
          state = state.copyWith(
            user: user,
            promoUsed: await _session.isPromoUsed(user.email),
          );
          return;
        } catch (_) {
          await _session.clearToken();
        }
      }
      if (await _restoreFromFirebase(lastProvider)) return;
      state = state.copyWith(isReady: true, lastProvider: lastProvider);
    } catch (_) {
      state = const AuthState(isReady: true);
    }
  }

  Future<void> login({
    required String email,
    required String password,
    String name = '',
    String referralCode = '',
  }) {
    return loginWithEmail(
      email: email,
      password: password,
      name: name,
      referralCode: referralCode,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String referralCode = '',
  }) async {
    await loginWithEmail(
      email: email,
      password: password,
      name: name,
      referralCode: referralCode,
    );
    if (phone.trim().isNotEmpty && state.hasToken) {
      try {
        await updateProfile(name: name, email: email, phone: phone);
      } catch (error) {
        debugPrint('PROFILE PHONE UPDATE FAILED: $error');
      }
    }
  }

  Future<void> loginWithEmailOtp({
    required String email,
    String name = '',
    String referralCode = '',
  }) async {
    final resolvedName = name.trim().isEmpty
        ? email.split('@').first
        : name.trim();
    final password = firebaseOtpPassword(email);
    state = state.copyWith(busy: true);
    try {
      if (!isFirebaseReady) {
        await _loginOrRegisterWithApi(
          email: email,
          password: password,
          name: resolvedName,
          referralCode: referralCode,
        );
        await _rememberProvider('email');
        return;
      }
      UserCredential credential;
      try {
        credential = await firebaseEmailLogin(email: email, password: password);
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found' &&
            e.code != 'invalid-credential' &&
            e.code != 'wrong-password') {
          throw firebaseApiException(e);
        }
        try {
          credential = await firebaseEmailRegister(
            name: resolvedName,
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (createError) {
          if (createError.code == 'email-already-in-use') {
            throw const ApiException(
              'This email is already registered with a different sign-in method.',
            );
          }
          throw firebaseApiException(createError);
        }
      }
      final user = credential.user;
      if (user == null) {
        throw const ApiException('Sign-in did not return a user.');
      }
      await _completeSocialLogin(
        user,
        provider: 'password',
        name: resolvedName,
        referralCode: referralCode,
      );
      await _rememberProvider('email');
    } on FirebaseAuthException catch (e) {
      throw firebaseApiException(e);
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> _loginOrRegisterWithApi({
    required String email,
    required String password,
    required String name,
    String referralCode = '',
  }) async {
    try {
      final result = await _api.login(email: email, password: password);
      await _applyAuth(result);
      return;
    } on ApiException {
      // First OTP login creates the backend account with the derived password.
    }
    try {
      final result = await _api.register(
        name: name,
        email: email,
        phone: '',
        password: password,
        referralCode: referralCode,
      );
      await _applyAuth(
        result,
        usedPromoAtSignup: referralCode.trim().isNotEmpty,
      );
    } on ApiException {
      final result = await _api.login(email: email, password: password);
      await _applyAuth(result);
    }
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
    String name = '',
    String referralCode = '',
  }) async {
    state = state.copyWith(busy: true);
    try {
      if (!isFirebaseReady) {
        final result = await _api.login(email: email, password: password);
        await _applyAuth(result);
        await _rememberProvider('email');
        return;
      }
      UserCredential credential;
      try {
        credential = await firebaseEmailLogin(email: email, password: password);
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found' &&
            e.code != 'invalid-credential' &&
            e.code != 'wrong-password') {
          throw firebaseApiException(e);
        }
        try {
          credential = await firebaseEmailRegister(
            name: name.trim().isEmpty ? email.split('@').first : name.trim(),
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (createError) {
          if (createError.code == 'email-already-in-use') {
            throw firebaseApiException(e);
          }
          throw firebaseApiException(createError);
        }
      }
      final user = credential.user;
      if (user == null) {
        throw const ApiException('Sign-in did not return a user.');
      }
      await _completeSocialLogin(
        user,
        provider: 'password',
        name: name,
        referralCode: referralCode,
      );
    } on FirebaseAuthException catch (e) {
      throw firebaseApiException(e);
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> loginWithGoogle({String referralCode = ''}) async {
    await _loginWithSocial(
      () => firebaseGoogleLogin(),
      provider: 'google',
      unavailableMessage: 'Google login is not available on this device.',
      referralCode: referralCode,
    );
  }

  Future<void> loginWithApple({String referralCode = ''}) async {
    await _loginWithSocial(
      () => firebaseAppleLogin(),
      provider: 'apple',
      unavailableMessage: 'Apple login is available on iPhone only.',
      available: isAppleLoginAvailable,
      referralCode: referralCode,
    );
  }

  Future<void> loginWithFacebook({String referralCode = ''}) async {
    await _loginWithSocial(
      () => firebaseFacebookLogin(),
      provider: 'facebook',
      unavailableMessage: 'Facebook login is not available on this device.',
      available: isFacebookLoginAvailable,
      referralCode: referralCode,
    );
  }

  Future<void> _loginWithSocial(
    Future<UserCredential?> Function() signIn, {
    required String provider,
    required String unavailableMessage,
    String referralCode = '',
    bool? available,
  }) async {
    if (!(available ?? isFirebaseReady)) {
      throw ApiException(unavailableMessage);
    }
    if (!isFirebaseReady) {
      throw const ApiException('Firebase is not initialized.');
    }
    state = state.copyWith(busy: true);
    try {
      final credential = await signIn();
      if (credential == null) return;
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const ApiException('Sign-in did not return a user.');
      }
      await _completeSocialLogin(
        firebaseUser,
        provider: provider,
        referralCode: referralCode,
      );
    } on FirebaseAuthException catch (e) {
      if (isAuthCanceled(e)) return;
      throw firebaseApiException(e);
    } catch (e) {
      if (isAuthCanceled(e)) return;
      rethrow;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> _completeSocialLogin(
    User firebaseUser, {
    required String provider,
    String name = '',
    String referralCode = '',
  }) async {
    final idToken = await firebaseUser.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const ApiException('Could not get Firebase ID token.');
    }
    final resolvedName = name.trim().isNotEmpty
        ? name.trim()
        : (firebaseUser.displayName?.trim().isNotEmpty == true
              ? firebaseUser.displayName!.trim()
              : (firebaseUserEmail(firebaseUser)?.split('@').first ??
                    'Traveler'));
    debugPrint('SOCIAL API provider=$provider name=$resolvedName');
    final result = await _api.socialLogin(
      idToken: idToken,
      provider: provider,
      name: resolvedName,
      referralCode: referralCode.trim(),
    );
    await _applyAuth(result, usedPromoAtSignup: referralCode.trim().isNotEmpty);
    await _rememberProvider(provider);
  }

  Future<void> _rememberProvider(String provider) async {
    await _session.saveLastProvider(provider);
    state = state.copyWith(lastProvider: provider);
  }

  void enterGuest() {
    state = state.copyWith(
      isReady: true,
      isAuthenticated: true,
      isGuest: true,
      user: mockUser,
      clearToken: true,
    );
  }

  Future<void> logout() async {
    final hadToken = state.hasToken;
    final lastProvider = state.lastProvider;
    state = AuthState(isReady: true, lastProvider: lastProvider);
    if (hadToken) {
      await _api.logout();
    }
    await firebaseSignOut();
    await _session.clearToken();
  }

  Future<void> refreshProfile() async {
    if (!state.hasToken) return;
    final fresh = await _api.profile();
    state = state.copyWith(
      user: fresh.copyWith(
        rewardsPoints: state.user.rewardsPoints,
        rewardsTier: state.user.rewardsTier,
        nextTierPoints: state.user.nextTierPoints,
        referralCode: state.user.referralCode,
        referredBy: state.user.referredBy,
      ),
    );
  }

  bool get canChangePassword {
    final provider = state.lastProvider;
    if (provider == 'email') return false;
    return isEmailPasswordUser ||
        provider == 'Email/Password' ||
        provider == 'password';
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    if (!state.hasToken) {
      throw const ApiException('Sign in to update your profile.');
    }
    state = state.copyWith(busy: true);
    try {
      final fresh = await _api.updateProfile(
        name: name,
        email: email,
        phone: phone ?? state.user.phone,
        previous: state.user,
      );
      state = state.copyWith(
        user: fresh.copyWith(
          rewardsPoints: state.user.rewardsPoints,
          rewardsTier: state.user.rewardsTier,
          nextTierPoints: state.user.nextTierPoints,
          referralCode: state.user.referralCode,
          referredBy: state.user.referredBy,
        ),
      );
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!isFirebaseReady) {
      throw const ApiException('Firebase is not initialized.');
    }
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? state.user.email;
    if (user == null || email.isEmpty) {
      throw const ApiException('Sign in to change your password.');
    }
    state = state.copyWith(busy: true);
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw firebaseApiException(e);
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> deleteAccount({String currentPassword = ''}) async {
    state = state.copyWith(busy: true);
    try {
      if (isFirebaseReady) {
        final user = FirebaseAuth.instance.currentUser;
        final email = user?.email ?? state.user.email;
        if (user != null && email.isNotEmpty) {
          final password = currentPassword.isNotEmpty
              ? currentPassword
              : (state.lastProvider == 'email'
                    ? firebaseOtpPassword(email)
                    : '');
          if (password.isNotEmpty) {
            await user.reauthenticateWithCredential(
              EmailAuthProvider.credential(email: email, password: password),
            );
          }
        }
        try {
          await _api.deleteAccount();
        } catch (_) {
          // Firebase delete still proceeds if the backend route is missing.
        }
        try {
          await user?.delete();
        } on FirebaseAuthException catch (e) {
          throw firebaseApiException(e);
        }
      } else {
        await _api.deleteAccount();
      }
      await firebaseSignOut();
      await _session.clearToken();
      state = AuthState(isReady: true, lastProvider: state.lastProvider);
    } on FirebaseAuthException catch (e) {
      throw firebaseApiException(e);
    } finally {
      if (state.busy) {
        state = state.copyWith(busy: false);
      }
    }
  }

  void updateUser(UserProfile user) {
    state = state.copyWith(user: user);
  }

  void syncBalance(double balance) {
    state = state.copyWith(user: state.user.copyWith(cashbackBalance: balance));
  }

  Future<void> markPromoUsed({int bonusMb = 0}) async {
    await _session.markPromoUsed(state.user.email);
    state = state.copyWith(
      promoUsed: true,
      user: state.user.copyWith(
        bonusMb: bonusMb > 0
            ? state.user.bonusMb + bonusMb
            : state.user.bonusMb,
      ),
    );
  }

  Future<bool> _restoreFromFirebase(String? lastProvider) async {
    if (!isFirebaseReady) return false;
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return false;
    try {
      await _completeSocialLogin(
        firebaseUser,
        provider: lastProvider == 'email' || lastProvider == 'Email/Password'
            ? 'Email/Password'
            : (lastProvider ?? 'google'),
        name: firebaseUser.displayName ?? '',
      );
      return true;
    } catch (error) {
      debugPrint('FIREBASE RESTORE SOCIAL LOGIN FAILED: $error');
      return false;
    }
  }

  Future<void> _applyAuth(
    AuthPayload result, {
    bool usedPromoAtSignup = false,
  }) async {
    if (result.token.isEmpty) {
      throw const FormatException('Missing auth token.');
    }
    await _session.saveToken(result.token);
    if (usedPromoAtSignup) {
      await _session.markPromoUsed(result.user.email);
    }
    state = state.copyWith(
      isReady: true,
      isAuthenticated: true,
      isGuest: false,
      token: result.token,
      user: result.user.copyWith(bonusMb: result.bonusMb),
      promoUsed:
          usedPromoAtSignup || await _session.isPromoUsed(result.user.email),
    );
  }
}

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    session: ref.watch(sessionStoreProvider),
    langCode: () => ref.read(localeProvider).code,
  );
});

final authStateProvider = StateNotifierProvider<AuthController, AuthState>((
  ref,
) {
  return AuthController(ref);
});

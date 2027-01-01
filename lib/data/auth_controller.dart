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
        } catch (e) {
          // Only a rejected token ends the session, not a bad connection.
          if (e is! ApiException || e.statusCode != 401) return;
          await _session.clearToken();
        }
      }
      if (await _restoreFromFirebase(lastProvider)) return;
      state = AuthState(isReady: true, lastProvider: lastProvider);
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

  Future<void> sendEmailOtp(String email) => _api.sendEmailOtp(email.trim());

  /// Signs in with the code sent by [sendEmailOtp]. Returns whether the server
  /// created a new account.
  Future<bool> loginWithEmailOtp({
    required String email,
    required String code,
    String name = '',
    String referralCode = '',
  }) async {
    final trimmedEmail = email.trim();
    final referral = referralCode.trim();
    state = state.copyWith(busy: true);
    try {
      final result = await _api.verifyEmailOtp(
        email: trimmedEmail,
        code: code.trim(),
        name: name.trim().isEmpty ? trimmedEmail.split('@').first : name.trim(),
        referralCode: referral,
      );
      // A Firebase session left from another account must not be restored later.
      await firebaseSignOut();
      await _rememberProvider('email');
      // Last, because the router leaves the login screens when this completes.
      await _applyAuth(
        result,
        usedPromoAtSignup: result.isNewUser && referral.isNotEmpty,
      );
      return result.isNewUser;
    } finally {
      state = state.copyWith(busy: false);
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
        throw ApiException(
          'Sign-in did not return a user.',
          localized: (l10n) => l10n.signInFailed,
        );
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
      unavailableMessage: (l10n) => l10n.loginUnavailable('Google'),
      referralCode: referralCode,
    );
  }

  Future<void> loginWithApple({String referralCode = ''}) async {
    await _loginWithSocial(
      () => firebaseAppleLogin(),
      provider: 'apple',
      unavailableMessage: (l10n) => l10n.appleLoginIphoneOnly,
      available: isAppleLoginAvailable,
      referralCode: referralCode,
    );
  }

  Future<void> loginWithFacebook({String referralCode = ''}) async {
    await _loginWithSocial(
      () => firebaseFacebookLogin(),
      provider: 'facebook',
      unavailableMessage: (l10n) => l10n.loginUnavailable('Facebook'),
      available: isFacebookLoginAvailable,
      referralCode: referralCode,
    );
  }

  Future<void> _loginWithSocial(
    Future<UserCredential?> Function() signIn, {
    required String provider,
    required String Function(AppLocalizations l10n) unavailableMessage,
    String referralCode = '',
    bool? available,
  }) async {
    if (!(available ?? isFirebaseReady)) {
      throw ApiException(
        '$provider login is not available.',
        localized: unavailableMessage,
      );
    }
    if (!isFirebaseReady) {
      throw ApiException(
        'Firebase is not initialized.',
        localized: (l10n) => l10n.errorSignInMethodDisabled,
      );
    }
    state = state.copyWith(busy: true);
    try {
      final credential = await signIn();
      if (credential == null) return;
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw ApiException(
          'Sign-in did not return a user.',
          localized: (l10n) => l10n.signInFailed,
        );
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
      throw ApiException(
        'Could not get Firebase ID token.',
        localized: (l10n) => l10n.signInFailed,
      );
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
      throw ApiException(
        'Sign in to update your profile.',
        localized: (l10n) => l10n.signInToUpdateProfile,
      );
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
      throw ApiException(
        'Firebase is not initialized.',
        localized: (l10n) => l10n.errorSignInMethodDisabled,
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? state.user.email;
    if (user == null || email.isEmpty) {
      throw ApiException(
        'Sign in to change your password.',
        localized: (l10n) => l10n.signInToChangePassword,
      );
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
      final user = isFirebaseReady ? FirebaseAuth.instance.currentUser : null;
      if (user == null) {
        // Email code accounts exist only on the server.
        await _api.deleteAccount();
      } else {
        final email = user.email ?? state.user.email;
        if (email.isNotEmpty) {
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
          await user.delete();
        } on FirebaseAuthException catch (e) {
          throw firebaseApiException(e);
        }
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
    langCode: () => ref.read(localeProvider).apiCode,
  );
});

final authStateProvider = StateNotifierProvider<AuthController, AuthState>((
  ref,
) {
  return AuthController(ref);
});

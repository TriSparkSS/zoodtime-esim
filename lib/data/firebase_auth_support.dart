import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../core/network/api_exception.dart';

bool get isFirebaseReady => Firebase.apps.isNotEmpty;

bool get isGoogleLoginAvailable => isFirebaseReady && !kIsWeb;

bool get isAppleLoginAvailable =>
    isFirebaseReady &&
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

bool get isFacebookLoginAvailable => isFirebaseReady && !kIsWeb;

bool get isEmailPasswordUser {
  if (!isFirebaseReady) return false;
  final user = FirebaseAuth.instance.currentUser;
  return user?.providerData.any((info) => info.providerId == 'password') ==
      true;
}

String firebaseBackendPassword(String uid) => 'ZoodFb_$uid';

/// Firebase password of email accounts created by older app versions. Needed
/// only to delete such an account.
String firebaseOtpPassword(String email) {
  final digest = sha256.convert(
    utf8.encode('esimo.email.otp:${email.trim().toLowerCase()}'),
  );
  return 'EsimoOtp_${digest.toString()}';
}

bool isAuthCanceled(Object error) {
  if (error is FirebaseAuthException) {
    return error.code == 'canceled' ||
        error.code == 'web-context-canceled' ||
        error.code == 'ERROR_CANCELLED' ||
        error.code == 'popup-closed-by-user';
  }
  if (error is SignInWithAppleAuthorizationException) {
    return error.code == AuthorizationErrorCode.canceled;
  }
  if (error is PlatformException) {
    final code = error.code.toLowerCase();
    return code.contains('cancel') ||
        code.contains('abort') ||
        code.contains('closed');
  }
  final text = error.toString().toLowerCase();
  return text.contains('cancel') ||
      text.contains('abort') ||
      text.contains('closed by user');
}

String firebaseAuthMessage(FirebaseAuthException error) {
  return switch (error.code) {
    'invalid-email' => 'Enter a valid email address.',
    'user-disabled' => 'This account has been disabled.',
    'user-not-found' => 'No account found for that email.',
    'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
    'email-already-in-use' => 'That email is already registered.',
    'weak-password' => 'Password should be at least 6 characters.',
    'network-request-failed' => 'Check your internet connection.',
    'operation-not-allowed' =>
      'This sign-in method is not enabled in Firebase.',
    'account-exists-with-different-credential' =>
      'An account already exists with this email. Sign in another way.',
    _ =>
      error.message?.isNotEmpty == true
          ? error.message!
          : 'Sign-in failed. Please try again.',
  };
}

ApiException firebaseApiException(FirebaseAuthException error) {
  return ApiException(firebaseAuthMessage(error), statusCode: 401);
}

String? firebaseUserEmail(User user) {
  if (user.email != null && user.email!.isNotEmpty) return user.email;
  for (final info in user.providerData) {
    if (info.email != null && info.email!.isNotEmpty) return info.email;
  }
  return null;
}

void printSocialLoginDetails({
  required String provider,
  required UserCredential credential,
  Map<String, Object?> extra = const {},
}) {
  final user = credential.user;
  final info = credential.additionalUserInfo;
  debugPrint('======== $provider LOGIN DETAIL ========');
  debugPrint('providerId: ${info?.providerId}');
  debugPrint('isNewUser: ${info?.isNewUser}');
  debugPrint('username: ${info?.username}');
  debugPrint('profile: ${info?.profile}');
  debugPrint('uid: ${user?.uid}');
  debugPrint('email: ${user?.email}');
  debugPrint('emailVerified: ${user?.emailVerified}');
  debugPrint('displayName: ${user?.displayName}');
  debugPrint('phoneNumber: ${user?.phoneNumber}');
  debugPrint('photoURL: ${user?.photoURL}');
  debugPrint('tenantId: ${user?.tenantId}');
  debugPrint('creationTime: ${user?.metadata.creationTime}');
  debugPrint('lastSignInTime: ${user?.metadata.lastSignInTime}');
  for (final item in user?.providerData ?? const <UserInfo>[]) {
    debugPrint(
      'providerData: provider=${item.providerId} uid=${item.uid} '
      'email=${item.email} name=${item.displayName} '
      'phone=${item.phoneNumber} photo=${item.photoURL}',
    );
  }
  if (extra.isNotEmpty) {
    extra.forEach((key, value) => debugPrint('$key: $value'));
  }
  debugPrint('=======================================');
}

Future<UserCredential> firebaseEmailLogin({
  required String email,
  required String password,
}) {
  return FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
}

Future<UserCredential> firebaseEmailRegister({
  required String name,
  required String email,
  required String password,
}) async {
  final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
    email: email,
    password: password,
  );
  await credential.user?.updateDisplayName(name);
  return credential;
}

Future<UserCredential?> firebaseGoogleLogin() async {
  try {
    final provider = GoogleAuthProvider()
      ..addScope('email')
      ..addScope('profile');
    final credential = await FirebaseAuth.instance.signInWithProvider(provider);
    printSocialLoginDetails(provider: 'GOOGLE', credential: credential);
    return credential;
  } catch (error) {
    if (isAuthCanceled(error)) {
      debugPrint('GOOGLE LOGIN CANCELED');
      return null;
    }
    debugPrint('GOOGLE LOGIN ERROR: $error');
    if (error is FirebaseAuthException) throw firebaseApiException(error);
    throw ApiException(error.toString());
  }
}

Future<UserCredential?> firebaseAppleLogin() async {
  try {
    final rawNonce = _generateNonce();
    final apple = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: _sha256ofString(rawNonce),
    );
    debugPrint('======== APPLE CREDENTIAL DETAIL ========');
    debugPrint('userIdentifier: ${apple.userIdentifier}');
    debugPrint('email: ${apple.email}');
    debugPrint('givenName: ${apple.givenName}');
    debugPrint('familyName: ${apple.familyName}');
    debugPrint('identityToken: ${apple.identityToken}');
    debugPrint('authorizationCode: ${apple.authorizationCode}');
    debugPrint('=======================================');
    final idToken = apple.identityToken;
    if (idToken == null || idToken.isEmpty) {
      throw const ApiException('Apple sign-in did not return a token.');
    }
    final credential = await FirebaseAuth.instance.signInWithCredential(
      OAuthProvider(
        'apple.com',
      ).credential(idToken: idToken, rawNonce: rawNonce),
    );
    final fullName = [
      apple.givenName,
      apple.familyName,
    ].where((part) => part != null && part.trim().isNotEmpty).join(' ');
    if (fullName.isNotEmpty &&
        (credential.user?.displayName == null ||
            credential.user!.displayName!.isEmpty)) {
      await credential.user?.updateDisplayName(fullName);
    }
    printSocialLoginDetails(
      provider: 'APPLE',
      credential: credential,
      extra: {
        'appleUserIdentifier': apple.userIdentifier,
        'appleEmail': apple.email,
        'appleGivenName': apple.givenName,
        'appleFamilyName': apple.familyName,
      },
    );
    return credential;
  } catch (error) {
    if (isAuthCanceled(error)) {
      debugPrint('APPLE LOGIN CANCELED');
      return null;
    }
    debugPrint('APPLE LOGIN ERROR: $error');
    if (error is FirebaseAuthException) throw firebaseApiException(error);
    if (error is ApiException) rethrow;
    throw ApiException(error.toString());
  }
}

Future<UserCredential?> firebaseFacebookLogin() async {
  try {
    final result = await FacebookAuth.instance.login(
      permissions: const ['email', 'public_profile'],
    );
    if (result.status == LoginStatus.cancelled) {
      debugPrint('FACEBOOK LOGIN CANCELED');
      return null;
    }
    if (result.status != LoginStatus.success || result.accessToken == null) {
      throw ApiException(
        result.message?.isNotEmpty == true
            ? result.message!
            : 'Facebook sign-in failed.',
      );
    }
    final token = result.accessToken!.tokenString;
    if (token.isEmpty) {
      throw const ApiException('Facebook sign-in did not return a token.');
    }
    final credential = await FirebaseAuth.instance.signInWithCredential(
      FacebookAuthProvider.credential(token),
    );
    printSocialLoginDetails(provider: 'FACEBOOK', credential: credential);
    return credential;
  } catch (error) {
    if (isAuthCanceled(error)) {
      debugPrint('FACEBOOK LOGIN CANCELED');
      return null;
    }
    debugPrint('FACEBOOK LOGIN ERROR: $error');
    if (error is FirebaseAuthException) throw firebaseApiException(error);
    if (error is ApiException) rethrow;
    throw ApiException(error.toString());
  }
}

Future<void> firebaseSignOut() async {
  if (!isFirebaseReady) return;
  try {
    await GoogleSignIn().signOut();
  } catch (_) {}
  try {
    await FacebookAuth.instance.logOut();
  } catch (_) {}
  await FirebaseAuth.instance.signOut();
}

String _generateNonce([int length = 32]) {
  const charset =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
  final random = Random.secure();
  return List.generate(
    length,
    (_) => charset[random.nextInt(charset.length)],
  ).join();
}

String _sha256ofString(String input) {
  return sha256.convert(utf8.encode(input)).toString();
}

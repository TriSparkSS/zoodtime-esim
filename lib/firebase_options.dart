// Generated from the project's Firebase Android/iOS config files.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  /// OAuth web client of the Firebase project. Google issues the ID token for
  /// this client, which is what Firebase Auth checks.
  static const String googleWebClientId =
      '609599612957-nuki5187d3ug7oh1tim26gjspggl2v6h.apps.googleusercontent.com';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase web is not configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Firebase is not configured for ${defaultTargetPlatform.name}.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyADCQY2ToJXWgilepBi5aGh9lAWwDKxobM',
    appId: '1:609599612957:android:9d2b1e6b201c30ae1fbef4',
    messagingSenderId: '609599612957',
    projectId: 'zood-esim',
    storageBucket: 'zood-esim.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDJnM_2woFT8r5wDMOnU51T-6gLxM_zK-E',
    appId: '1:609599612957:ios:beafb703ab815d671fbef4',
    messagingSenderId: '609599612957',
    projectId: 'zood-esim',
    storageBucket: 'zood-esim.firebasestorage.app',
    iosBundleId: 'com.zoodesimnew',
  );
}

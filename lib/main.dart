import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'data/session_store.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // macOS/desktop and missing native config still allow the app to start.
  }
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  final savedLanguage = AppLanguage.fromCode(
    await SessionStore().readLanguage() ?? AppLanguage.en.code,
  );
  runApp(
    ProviderScope(
      overrides: [localeProvider.overrideWith((ref) => savedLanguage)],
      child: const EsimApp(),
    ),
  );
}

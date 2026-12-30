import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/glass.dart';
import 'data/providers.dart';
import 'features/shell/app_router.dart';
import 'l10n/app_localizations.dart';
import 'l10n/fallback_material_localizations.dart';

class EsimApp extends ConsumerWidget {
  const EsimApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionBootstrapProvider);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);



    return MaterialApp.router(
      title: 'eSIMo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
      ],
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return const Locale('en');
        for (final s in supported) {
          if (s.languageCode == locale.languageCode) return s;
        }
        return const Locale('en');
      },
      builder: (context, child) {
        return GlassBackground(
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: router,
    );
  }
}

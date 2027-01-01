import 'dart:convert';

import 'package:esimnew/app.dart';
import 'package:esimnew/core/network/api_client.dart';
import 'package:esimnew/data/providers.dart';
import 'package:esimnew/features/auth/session_splash.dart';
import 'package:esimnew/features/shell/app_router.dart';
import 'package:esimnew/l10n/app_localizations.dart';
import 'package:esimnew/models/country.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Texts that are the same in every language: brands, models, codes, numbers
/// and the name of the chosen language.
final _neutral = RegExp(
  '^(${[
    'eSIMo', 'Apple Pay', 'USD', 'ICCID:?', 'AM', 'ESI-.*', 'https://.*',
    // Flag placeholders, dial pad keys and plan codes.
    '[A-Z]{2,4}', r'[a-z]{2}-\d+gb-\d+',
    'Alex Morgan', r'alex\.morgan@email\.com',
    r'iPhone[^()]*', r'iPhone SE \(2020, 2022\)', 'Apple iP.*',
    'Samsung Galaxy', 'Galaxy A.*', 'Google Pixel', 'Pixel Fold', 'Xiaomi.*',
    'OnePlus.*', 'Oppo.*', 'Honor.*', 'Sony.*', 'Huawei.*',
    r'[\d.,]+ ?[GM]B', r'-?\$[\d.,]+',
  ].join('|')})\$',
);

/// Words that are spelled the same as in English.
const _sameWord = {
  'es': {'Popular', 'Local', 'Regional', 'Global', 'Chat', 'Chile', 'Cuba'},
  'de': {'Name', 'Regional', 'Global', 'Tarif', 'Online', 'Cashback · Japan', 'Cashback · Thailand'},
  'fr': {'Inactive', 'Instructions', 'Local', 'Destinations', 'Notifications'},
};

void main() {
  late ProviderContainer container;

  setUp(() => SharedPreferences.setMockInitialValues({'device_id': 'dev-1'}));

  Future<void> settle(WidgetTester tester) async {
    // Home has a repeating timer, so pumpAndSettle would never end.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> start(WidgetTester tester, {bool guest = true}) async {
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Debug-only styling hint from the FAQ tiles, unrelated to the texts.
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if ('${details.exception}'.startsWith('ListTile background color')) return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);
    container = ProviderContainer(
      overrides: [
        splashDoneProvider.overrideWith((ref) => true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const EsimApp(),
      ),
    );
    await settle(tester);
    if (guest) container.read(authStateProvider.notifier).enterGuest();
    await settle(tester);
  }

  Set<String> texts(WidgetTester tester) => {
    for (final widget in tester.widgetList<Text>(find.byType(Text)))
      if (widget.data case final text?)
        text.replaceAll(RegExp('[\u2066\u2069]'), '').replaceAll('\u00A0', ' ').trim(),
    for (final field in tester.widgetList<TextField>(find.byType(TextField)))
      ...[
        ?field.decoration?.hintText,
        ?field.decoration?.labelText,
      ],
    for (final tip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
      ?tip.message,
  };

  GoRouter router() => container.read(appRouterProvider);

  Future<void> checkScreen(WidgetTester tester, String name) async {
    void choose(AppLanguage language) =>
        container.read(localeProvider.notifier).state = language;

    choose(AppLanguage.en);
    await settle(tester);
    final english = texts(tester);
    expect(english, isNotEmpty, reason: name);
    for (final language in AppLanguage.values) {
      if (language == AppLanguage.en) continue;
      choose(language);
      await settle(tester);
      final country = {
        for (final c in container.read(countriesProvider))
          AppLocalizations(language).countryName(c.id),
      };
      final same = texts(tester).intersection(english).where(
        (text) =>
            text.contains(RegExp('[A-Za-z]{2}')) &&
            !_neutral.hasMatch(text) &&
            !country.contains(text) &&
            !(_sameWord[language.code]?.contains(text) ?? false),
      );
      expect(same, isEmpty, reason: '$name in ${language.code}');
    }
  }

  testWidgets('login follows the language at once', (tester) async {
    await start(tester, guest: false);
    await checkScreen(tester, 'login');
  });

  for (final path in [
    '/home',
    '/home/search',
    '/home/country/jp',
    '/home/country/jp/package/jp-3gb-15',
    '/home/country/de?scope=regional&region=europe',
    '/home/country/us?scope=global',
    '/esims',
    '/profile',
    '/profile/account',
    '/profile/devices',
    '/profile/instructions',
    '/profile/support',
    '/profile/wallet',
    '/profile/wallet/history',
    '/profile/wallet/invite',
    '/profile/wallet/pay?amount=10',
    '/phone',
    '/phone/numbers',
    '/phone/dial',
    '/phone/settings',
    '/payment-success',
    '/install/demo',
  ]) {
    testWidgets('$path follows the language at once', (tester) async {
      await start(tester);
      router().go(path);
      await settle(tester);
      await checkScreen(tester, path);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final scope in [PlanScope.regional, PlanScope.global]) {
    testWidgets('home ${scope.name} tab follows the language', (tester) async {
      await start(tester);
      container.read(homeScopeFilterProvider.notifier).state = scope;
      await settle(tester);
      await checkScreen(tester, 'home ${scope.name}');
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('bought eSIM and checkout follow the language', (tester) async {
    await start(tester);
    final country = container
        .read(countriesProvider)
        .firstWhere((c) => c.id == 'jp');
    container.read(checkoutSelectionProvider.notifier).state =
        CheckoutSelection(
          country: country,
          plan: container.read(plansProvider('jp')).first,
        );
    router().go('/checkout');
    await settle(tester);
    await checkScreen(tester, 'checkout');

    await tester.tap(find.text('الدفع'));
    await settle(tester);
    final esim = container.read(ownedEsimsProvider).single;
    await checkScreen(tester, 'eSIM ready');
    router().go('/esims');
    await settle(tester);
    await checkScreen(tester, 'my eSIMs');
    // Leave the list first so the card's Hero flight is not part of the test.
    router().go('/profile');
    await settle(tester);
    router().go('/esims/${esim.id}');
    await settle(tester);
    await checkScreen(tester, 'eSIM details');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('the server gets its own language codes and is asked again', () async {
    SharedPreferences.setMockInitialValues({'auth_token': 'token'});
    final requests = <http.Request>[];
    late final ProviderContainer container;
    container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            session: ref.watch(sessionStoreProvider),
            langCode: () => ref.read(localeProvider).apiCode,
            httpClient: MockClient((request) async {
              requests.add(request);
              return http.Response(
                jsonEncode({'success': true, 'data': <String, Object>{}}),
                200,
              );
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(sessionBootstrapProvider);
    await pumpEventQueue();
    expect(container.read(authStateProvider).hasToken, isTrue);

    requests.clear();
    container.read(localeProvider.notifier).state = AppLanguage.tj;
    container.read(sessionBootstrapProvider);
    await pumpEventQueue();

    expect(
      requests.map((r) => r.url.path),
      containsAll([
        '/api/user/banners',
        '/api/user/notifications',
        '/api/user/esim/countries',
        '/api/user/esim/orders',
      ]),
    );
    for (final request in requests) {
      expect(request.url.queryParameters['lang'], 'tg');
      expect(request.headers['Accept-Language'], 'tg');
    }
  });

  test('the chosen language is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ProviderContainer();
    addTearDown(store.dispose);
    final session = store.read(sessionStoreProvider);
    expect(await session.readLanguage(), isNull);
    await session.saveLanguage('fr');
    expect(await session.readLanguage(), 'fr');
  });
}

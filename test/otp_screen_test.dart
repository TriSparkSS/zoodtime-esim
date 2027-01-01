import 'package:esimnew/core/network/api_client.dart';
import 'package:esimnew/data/providers.dart';
import 'package:esimnew/features/auth/otp_screen.dart';
import 'package:esimnew/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the consent sentence contains both links in every language', () {
    for (final language in AppLanguage.values) {
      final l10n = AppLocalizations(language);
      final terms = l10n.authTerms.indexOf(l10n.authTermsLink);
      expect(terms, isNonNegative, reason: language.code);
      expect(
        l10n.authTerms.indexOf(l10n.authPrivacyLink),
        greaterThan(terms),
        reason: language.code,
      );
    }
  });

  testWidgets('a complete code is checked without a button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final requests = <http.Request>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWith(
            (ref) => ApiClient(
              session: ref.watch(sessionStoreProvider),
              langCode: () => 'en',
              httpClient: MockClient((request) async {
                requests.add(request);
                return http.Response('{"success":false,"message":"Wrong"}', 422);
              }),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: OtpScreen(email: 'user@example.com'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FilledButton), findsNothing);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump(const Duration(milliseconds: 50));
    expect(requests, isEmpty);

    await tester.enterText(find.byType(TextField), '123456');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(requests, hasLength(1));
    expect(requests.single.body, contains('123456'));

    // A rejected code is cleared and can be typed again.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    expect(field.focusNode!.hasFocus, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('OTP field keeps focus until all 6 digits are entered', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: OtpScreen(email: 'user@example.com'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(TextField), findsOneWidget);

    final fieldFinder = find.byType(TextField);
    expect(tester.widget<TextField>(fieldFinder).focusNode?.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.enterText(fieldFinder, '1');
    await tester.pump();

    expect(
      find.descendant(of: find.byType(Row), matching: find.text('1')),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(fieldFinder).focusNode?.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.enterText(fieldFinder, '12345');
    await tester.pump();

    expect(
      find.descendant(of: find.byType(Row), matching: find.text('5')),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(fieldFinder).focusNode?.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

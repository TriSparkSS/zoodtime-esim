import 'package:esimnew/features/auth/otp_screen.dart';
import 'package:esimnew/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

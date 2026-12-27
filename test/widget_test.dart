import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:esimnew/app.dart';

void main() {
  testWidgets('App boots to auth screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EsimApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Welcome back'), findsOneWidget);
  });
}

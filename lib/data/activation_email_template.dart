import 'package:flutter/services.dart';

/// One HTML file per language. Layout stays the same; only the strings change.
///
/// Selection:
/// 1. Read `order.locale` from the purchase record
/// 2. Pick the matching template (RU / EN / …)
/// 3. Fall back to English if locale is missing or unsupported
class ActivationEmailTemplate {
  static const supported = {'en', 'ru'};
  static const defaultLanguage = 'en';

  static String languageCode(String? locale) {
    final code =
        (locale ?? '').trim().toLowerCase().split(RegExp(r'[_-]')).first;
    return supported.contains(code) ? code : defaultLanguage;
  }

  static String assetPath(String? locale) =>
      'assets/emails/esim_activation_${languageCode(locale)}.html';

  static Future<String> load(
    String? locale, {
    Map<String, String> values = const {},
  }) async {
    var html = await rootBundle.loadString(assetPath(locale));
    values.forEach((key, value) {
      html = html.replaceAll('{{$key}}', value);
    });
    return html;
  }
}

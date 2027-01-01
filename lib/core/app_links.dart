import 'package:url_launcher/url_launcher.dart';

import 'network/api_config.dart';

abstract final class AppLinks {
  /// [lang] is `AppLanguage.apiCode`. Unknown languages open in English.
  static String privacy(String lang) =>
      '${ApiConfig.baseUrl}/privacy?lang=$lang';
  static String terms(String lang) => '${ApiConfig.baseUrl}/terms?lang=$lang';
}

Future<void> openAppLink(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
  } catch (_) {
    // No browser available on this device.
  }
}

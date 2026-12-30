import 'package:url_launcher/url_launcher.dart';

import 'network/api_config.dart';

abstract final class AppLinks {
  static const privacy = '${ApiConfig.baseUrl}/privacy';
  static const terms = '${ApiConfig.baseUrl}/terms';

  /// Add the video guides address here to show the row on the profile page.
  static const videoGuides = '';
}

Future<void> openAppLink(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
  } catch (_) {
    // No browser available on this device.
  }
}

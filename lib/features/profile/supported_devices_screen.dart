import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/esim_support_notice.dart';
import '../../core/widgets/glass.dart';
import '../../l10n/app_localizations.dart';

/// Common models only. Availability can differ by country and carrier version.
List<(String, List<String>)> _devices(AppLocalizations l10n) => [
  (
    'Apple iPhone',
    [
      'iPhone XR, XS, XS Max',
      l10n.deviceSeriesAndNewer('iPhone 11, 12, 13, 14, 15, 16, 17'),
      'iPhone Air',
      'iPhone SE (2020, 2022)',
    ],
  ),
  (
    'Apple iPad (Wi-Fi + Cellular)',
    [
      l10n.deviceSinceGeneration('iPad Pro 11"', 1),
      l10n.deviceSinceGeneration('iPad Pro 12.9"', 3),
      l10n.deviceSinceGeneration('iPad Air', 3),
      l10n.deviceSinceGeneration('iPad', 7),
      l10n.deviceSinceGeneration('iPad mini', 5),
    ],
  ),
  (
    'Samsung Galaxy',
    [
      l10n.deviceSeries('Galaxy S20, S21, S22, S23, S24, S25'),
      l10n.deviceSeries('Galaxy Note20'),
      l10n.deviceSeries('Galaxy Z Flip, Z Fold'),
      'Galaxy A54, A55',
    ],
  ),
  (
    'Google Pixel',
    [
      l10n.deviceSeriesAndNewer('Pixel 3a, 4, 5, 6, 7, 8, 9'),
      'Pixel Fold',
    ],
  ),
  (
    'Xiaomi',
    ['Xiaomi 12T Pro', 'Xiaomi 13, 13 Pro, 13 Lite', 'Xiaomi 14, 14 Pro'],
  ),
  (
    l10n.otherBrands,
    [
      l10n.deviceSinceYear('Motorola Razr', 2019),
      l10n.deviceSeries('Motorola Edge 40'),
      'OnePlus 11, 12, 13',
      'Oppo Find X3 Pro, Find X5 Pro',
      'Honor Magic4 Pro, Magic5 Pro',
      'Sony Xperia 1 IV, 5 IV, 10 IV',
      'Huawei P40, P40 Pro, Mate 40 Pro',
    ],
  ),
];

class SupportedDevicesScreen extends StatelessWidget {
  const SupportedDevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.supportedDevices)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const EsimSupportNotice(padding: EdgeInsets.only(bottom: 12)),
            _Section(
              title: l10n.howToCheckEsim,
              lines: [
                l10n.checkEsimDial,
                l10n.checkEsimIphone,
                l10n.checkEsimAndroid,
              ],
            ),
            _Section(
              title: l10n.beforeYouBuy,
              lines: [
                l10n.esimLimitHardware,
                l10n.esimLimitCarrierLock,
                l10n.esimLimitChina,
                l10n.esimLimitRegion,
              ],
            ),
            for (final (brand, models) in _devices(l10n))
              _Section(title: brand, lines: models),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardFill(isDark),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 6,
                      color: AppColors.popular,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(fontSize: 13.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

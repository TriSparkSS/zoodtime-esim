import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';

/// Opens the system share sheet so the user can send the referral
/// anywhere (Messages, WhatsApp, Mail, and so on).
Future<void> shareReferralCode(BuildContext context, String code) async {
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final trimmed = code.trim();
  final message = trimmed.isEmpty
      ? l10n.referralExplain
      : '${l10n.referralExplain}\n\n${l10n.yourReferralCode}: $trimmed';

  final origin = _shareOrigin(context);
  await Share.share(
    message,
    subject: l10n.shareAndEarn,
    sharePositionOrigin: origin,
  );
}

Rect _shareOrigin(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box != null && box.hasSize && box.size.longestSide > 0) {
    final offset = box.localToGlobal(Offset.zero);
    return offset & box.size;
  }
  final size = MediaQuery.sizeOf(context);
  return Rect.fromLTWH(size.width / 4, size.height / 3, size.width / 2, 80);
}

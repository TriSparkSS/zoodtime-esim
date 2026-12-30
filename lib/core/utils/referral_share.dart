import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';

/// Opens the system share sheet so the user can send the referral
/// anywhere (Messages, WhatsApp, Mail, and so on).
Future<void> shareReferralCode(BuildContext context, String code) async {
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final message = _referralMessage(l10n, code);

  final origin = _shareOrigin(context);
  await Share.share(
    message,
    subject: l10n.shareAndEarn,
    sharePositionOrigin: origin,
  );
}

String _referralMessage(AppLocalizations l10n, String code) {
  final trimmed = code.trim();
  return trimmed.isEmpty
      ? l10n.referralExplain
      : '${l10n.referralExplain}\n\n${l10n.yourReferralCode}: $trimmed';
}

/// Opens a new text message with the referral code filled in. The user picks
/// the contact there, so the app needs no access to their contacts.
Future<void> inviteFromContacts(BuildContext context, String code) async {
  final body = Uri.encodeComponent(
    _referralMessage(AppLocalizations.of(context), code),
  );
  // iOS expects "&body=" when there is no recipient.
  final separator = Theme.of(context).platform == TargetPlatform.iOS ? '&' : '?';
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse('sms:${separator}body=$body'));
  } catch (_) {
    // No messaging app, for example on a tablet or simulator.
  }
  if (!opened && context.mounted) await shareReferralCode(context, code);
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

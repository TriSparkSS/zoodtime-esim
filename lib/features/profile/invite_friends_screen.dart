import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/referral_share.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class InviteFriendsScreen extends ConsumerWidget {
  const InviteFriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = ref.watch(userProvider).referralCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SoftSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.referAFriend),
          centerTitle: true,
          leadingWidth: 104,
          leading: TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.popular,
              padding: const EdgeInsetsDirectional.only(start: 12),
              alignment: AlignmentDirectional.centerStart,
            ),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            label: Text(
              l10n.previousPage,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const _ReferBanner(),
            const SizedBox(height: 22),
            Text(
              l10n.shareYourCode,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                l10n.referralExplain,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, height: 1.45),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
              decoration: BoxDecoration(
                color: AppColors.cardFill(isDark),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourReferralCode,
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          code,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.copyCode,
                    icon: const Icon(Icons.copy_rounded, size: 22),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: code));
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.codeCopied)),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InviteButton(
              icon: Icons.share_outlined,
              label: l10n.shareReferralCodeAction,
              background: AppColors.popular,
              foreground: Colors.white,
              onPressed: () => shareReferralCode(context, code),
            ),
            const SizedBox(height: 12),
            _InviteButton(
              icon: Icons.person_outline_rounded,
              label: l10n.inviteFromContacts,
              background: isDark
                  ? const Color(0xFF1D3A57)
                  : const Color(0xFFCFE9FB),
              foreground: isDark ? Colors.white : const Color(0xFF1668B8),
              onPressed: () => inviteFromContacts(context, code),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferBanner extends StatelessWidget {
  const _ReferBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 230),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF1B7F9E), Color(0xFF1F9A63), Color(0xFF23A05F)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: -34,
            bottom: -34,
            child: Icon(
              Icons.card_giftcard_rounded,
              size: 190,
              color: Color(0x1FFFFFFF),
            ),
          ),
          const Positioned(
            right: 18,
            top: 16,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 38,
              color: Color(0x33FFFFFF),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.referBannerTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.earnOneDollar,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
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

class _InviteButton extends StatelessWidget {
  const _InviteButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        icon: Icon(icon, size: 22),
        label: Text(label),
      ),
    );
  }
}

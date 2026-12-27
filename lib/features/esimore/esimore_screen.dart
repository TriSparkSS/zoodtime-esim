import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/referral_share.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';

class EsimoreScreen extends ConsumerStatefulWidget {
  const EsimoreScreen({super.key});

  @override
  ConsumerState<EsimoreScreen> createState() => _EsimoreScreenState();
}

class _EsimoreScreenState extends ConsumerState<EsimoreScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) claimReferralPayouts(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(userProvider);
    final referrals = ref.watch(referralsProvider);
    final earned = referrals.fold<double>(0, (s, r) => s + r.amount);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Text(
              l10n.esimor,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.earnOneDollar,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.lightMuted,
                  ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.walletGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cashbackBalance,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    Formatters.money(user.cashbackBalance),
                    style: AppTheme.priceStyle(
                      context,
                      fontSize: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.referralExplain,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatChip(
                          label: l10n.successfulReferrals,
                          value: '${referrals.length}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatChip(
                          label: l10n.useAsCredit,
                          value: Formatters.money(earned),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.yourReferralCode,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            user.referralCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.lightText,
                        ),
                        onPressed: () =>
                            shareReferralCode(context, user.referralCode),
                        icon: const Icon(Icons.ios_share_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: l10n.shareAndEarn,
                    variant: ButtonVariant.yellow,
                    icon: Icons.ios_share_rounded,
                    onPressed: () =>
                        shareReferralCode(context, user.referralCode),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: l10n.useCredit,
              onPressed: () => context.go('/home'),
            ),
            const SizedBox(height: 10),
            TextButton(
                onPressed: () => _simulateFriend(context),
              child: Text(l10n.simulateReferral),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.successfulReferrals,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (referrals.isEmpty)
              Text(
                l10n.earnOneDollar,
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              ...referrals.map((r) => _ReferralTile(record: r, l10n: l10n)),
          ],
        ),
      ),
    );
  }

  void _simulateFriend(BuildContext context) {
    final names = ['Taylor', 'Riley', 'Jordan', 'Casey'];
    final name = names[DateTime.now().second % names.length];
    recordReferralSignup(ref, ref.read(userProvider).referralCode, name);
    claimReferralPayouts(ref);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name · \$1')),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralTile extends StatelessWidget {
  const _ReferralTile({required this.record, required this.l10n});

  final ReferralRecord record;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.accentSoft,
            child: Text(
              record.friendName[0],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.friendName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  l10n.friendJoined,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            Formatters.money(record.amount),
            style: AppTheme.priceStyle(
              context,
              fontSize: 16,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

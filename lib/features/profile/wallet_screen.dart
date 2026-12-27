import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(walletStateProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(userProvider);
    final wallet = ref.watch(walletStateProvider);
    final txs = wallet.transactions;

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Wallet')),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(walletStateProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.walletGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.bonusBalance,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Formatters.money(user.cashbackBalance),
                      style: AppTheme.priceStyle(
                        context,
                        fontSize: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.walletReferralOnly,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        height: 1.35,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Transaction history',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (txs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'No transactions yet',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ...txs.map((t) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor:
                        (t.isCredit ? AppColors.success : AppColors.error)
                            .withValues(alpha: 0.12),
                    child: Icon(
                      t.isCredit ? Icons.south_west : Icons.north_east,
                      color: t.isCredit ? AppColors.success : AppColors.error,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    t.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(Formatters.dateTime(t.timestamp)),
                  trailing: Text(
                    '${t.isCredit ? '+' : '-'}${Formatters.money(t.amount)}',
                    style: AppTheme.priceStyle(
                      context,
                      fontSize: 15,
                      color: t.isCredit ? AppColors.success : AppColors.error,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

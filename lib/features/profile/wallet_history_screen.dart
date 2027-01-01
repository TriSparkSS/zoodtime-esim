import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';

class WalletHistoryScreen extends ConsumerStatefulWidget {
  const WalletHistoryScreen({super.key});

  @override
  ConsumerState<WalletHistoryScreen> createState() =>
      _WalletHistoryScreenState();
}

class _WalletHistoryScreenState extends ConsumerState<WalletHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    try {
      await ref.read(walletStateProvider.notifier).refresh();
    } catch (_) {
      // Keep showing the last known transactions.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallet = ref.watch(walletStateProvider);
    final txs = wallet.transactions;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Darker than the brand green and red, which are too faint as text.
    final creditColor = isDark ? AppColors.success : const Color(0xFF15803D);
    final debitColor = isDark ? AppColors.error : const Color(0xFFB91C1C);

    return SoftSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.transactionHistory), centerTitle: true),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (txs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Center(
                    child: wallet.loading
                        ? const CircularProgressIndicator()
                        : Text(l10n.noTransactions),
                  ),
                ),
              for (final t in txs)
                _TransactionTile(
                  transaction: t,
                  color: t.isCredit ? creditColor : debitColor,
                  isDark: isDark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.color,
    required this.isDark,
  });

  final WalletTransaction transaction;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardFill(isDark),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow(isDark),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              t.isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).transactionTitle(t.title),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).dateTime(t.timestamp),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkMuted
                        : const Color(0xFF526173),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${t.isCredit ? '+' : '-'}${Formatters.money(t.amount)}',
            textDirection: TextDirection.ltr,
            style: AppTheme.priceStyle(context, fontSize: 17, color: color),
          ),
        ],
      ),
    );
  }
}

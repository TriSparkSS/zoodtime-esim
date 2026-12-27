import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/pill_tag.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owned_esim.dart';

class EsimDetailScreen extends ConsumerWidget {
  const EsimDetailScreen({super.key, required this.esimId});

  final String esimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final esims = ref.watch(ownedEsimsProvider);
    final esim = esims.where((e) => e.id == esimId).firstOrNull;
    final history = ref.watch(usageHistoryProvider);

    if (esim == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(),
        body: const Center(child: Text('eSIM not found')),
      );
    }

    final statusLabel = switch (esim.status) {
      EsimStatus.active => 'Active',
      EsimStatus.expired => 'Expired',
      EsimStatus.inactive => 'Inactive',
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(esim.countryName)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Hero(
            tag: 'esim-${esim.id}',
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.walletGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    CountryFlagImage(
                      countryId: esim.countryId,
                      size: 48,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    const SizedBox(height: 8),
                    PillTag.status(statusLabel),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: esim.usageRatio),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: value,
                                strokeWidth: 12,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                valueColor: AlwaysStoppedAnimation(
                                  value > 0.85
                                      ? AppColors.warning
                                      : Colors.white,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      Formatters.dataAmount(esim.remainingGb),
                                      style: AppTheme.priceStyle(
                                        context,
                                        fontSize: 28,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'left',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${Formatters.dataAmount(esim.dataUsedGb)} of ${Formatters.dataAmount(esim.dataTotalGb)} used',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Usage this week',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: history.map((p) {
                final max = history
                    .map((e) => e.gb)
                    .reduce((a, b) => a > b ? a : b);
                final h = (p.gb / max) * 90;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: h.clamp(8, 90),
                          decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(p.label, style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _ActionPill(
                  label: l10n.topUp,
                  icon: Icons.add_rounded,
                  filled: true,
                  onTap: () {
                    ref.read(ownedEsimsProvider.notifier).topUp(esim.id, 1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.topUp)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionPill(
                  label: l10n.showQr,
                  icon: Icons.qr_code_2_rounded,
                  filled: false,
                  onTap: () => context.push('/install/${esim.id}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoCard(
            rows: [
              (
                l10n.tariff,
                '${esim.countryName} ${Formatters.dataAmount(esim.dataTotalGb)} ${Formatters.days(esim.daysRemaining)}',
              ),
              (l10n.daysRemaining, '${esim.daysRemaining}'),
              (l10n.iccidLabel.replaceAll(':', ''), _formatIccid(esim.iccid)),
              (l10n.activatedOn, Formatters.shortDate(esim.activatedAt)),
            ],
          ),
          SizedBox(height: 100)
        ],
      ),
    );
  }
}

String _formatIccid(String raw) {
  final digits = raw.replaceAll(RegExp(r'\s'), '');
  if (digits.isEmpty) return raw;
  final chunks = <String>[];
  for (var i = 0; i < digits.length; i += 5) {
    chunks.add(digits.substring(i, i + 5 > digits.length ? digits.length : i + 5));
  }
  return chunks.join(' ');
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: filled
          ? DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(999),
                  child: _PillContent(
                    label: label,
                    icon: icon,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(999),
                child: _PillContent(
                  label: label,
                  icon: icon,
                  color: AppColors.lightText,
                ),
              ),
            ),
    );
  }
}

class _PillContent extends StatelessWidget {
  const _PillContent({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, color: Color(0xFFEEF2F7)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rows[i].$1,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8A97A8),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: Color(0xFF0B1E3D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

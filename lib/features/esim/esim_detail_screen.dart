import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_image.dart';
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

    if (esim == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(),
        body: Center(child: Text(l10n.esimNotFound)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.placeName(esim.countryName))),
      body: ListView(
        // Moves only when the content really doesn't fit the screen.
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.paddingOf(context).bottom + 12,
        ),
        children: [
          Hero(
            tag: 'esim-${esim.id}',
            child: Material(
              color: Colors.transparent,
              child: _UsageCard(esim: esim),
            ),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 12),
          _InfoCard(
            rows: [
              (
                l10n.tariff,
                '${l10n.placeName(esim.countryName)} ${Formatters.dataAmount(esim.dataTotalGb)} ${l10n.days(esim.daysRemaining)}',
              ),
              (l10n.daysRemaining, '${esim.daysRemaining}'),
              (l10n.iccidLabel.replaceAll(':', ''), _formatIccid(esim.iccid)),
              (l10n.activatedOn, l10n.shortDate(esim.activatedAt)),
            ],
          ),
        ],
      ),
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({required this.esim});

  final OwnedEsim esim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColor = switch (esim.status) {
      EsimStatus.active => AppColors.success,
      EsimStatus.expired => AppColors.error,
      EsimStatus.inactive => AppColors.warning,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.walletGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            height: 108,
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
                      strokeWidth: 9,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(
                        value > 0.85 ? AppColors.warning : Colors.white,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              Formatters.dataAmount(esim.remainingGb),
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: AppTheme.priceStyle(
                                context,
                                fontSize: 21,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              l10n.dataLeft,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CountryFlagImage(
                      countryId: esim.countryId,
                      size: 36,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    // Solid white, so the status is readable on the blue card.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.esimStatus(esim.status),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.dataUsedOf(
                    Formatters.dataAmount(esim.dataUsedGb),
                    Formatters.dataAmount(esim.dataTotalGb),
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.95),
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

String _formatIccid(String raw) {
  final digits = raw.replaceAll(RegExp(r'\s'), '');
  if (digits.isEmpty) return raw;
  final chunks = <String>[];
  for (var i = 0; i < digits.length; i += 5) {
    chunks.add(digits.substring(i, i + 5 > digits.length ? digits.length : i + 5));
  }
  // The marks keep the groups in order inside right-to-left text.
  return '\u2066${chunks.join(' ')}\u2069';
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
      height: 48,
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
              padding: const EdgeInsets.symmetric(vertical: 11),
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

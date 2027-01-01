import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'glass.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.usedGb,
    required this.totalGb,
    this.flag,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double usedGb;
  final double totalGb;
  final String? flag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining = (totalGb - usedGb).clamp(0, totalGb);
    final ratio = totalGb == 0 ? 0.0 : (usedGb / totalGb).clamp(0.0, 1.0);

    return GlassPanel(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      intensity: GlassIntensity.strong,
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF0B1F3A).withValues(alpha: 0.88),
          const Color(0xFF155E75).withValues(alpha: 0.82),
          const Color(0xFF0F766E).withValues(alpha: 0.78),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (flag != null) ...[
                Text(flag!, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            Formatters.dataAmount(remaining.toDouble()),
            style: AppTheme.priceStyle(
              context,
              fontSize: 32,
              color: Colors.white,
            ),
          ),
          Text(
            l10n.dataRemainingOf(Formatters.dataAmount(totalGb)),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(
                    ratio > 0.85 ? AppColors.warning : Colors.white,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.dataUsed(Formatters.dataAmount(usedGb)),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

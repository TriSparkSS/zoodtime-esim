import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'country_image.dart';
import 'glass.dart';

class CountryFlagTile extends StatelessWidget {
  const CountryFlagTile({
    super.key,
    required this.countryId,
    required this.name,
    required this.startingPrice,
    required this.imageUrl,
    required this.onTap,
    this.compact = false,
    this.subtitle,
  });

  final String countryId;
  final String name;
  final double startingPrice;
  final String imageUrl;
  final VoidCallback onTap;
  final bool compact;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final priceLabel = l10n.fromPrice(Formatters.money(startingPrice));

    if (compact) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Material(
        color: AppColors.cardFill(isDark),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow(isDark),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                CountryFlagImage(
                  countryId: countryId,
                  size: 34,
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isDark ? Colors.white : AppColors.lightText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GlassPanel(
      width: 156,
      borderRadius: 22,
      padding: EdgeInsets.zero,
      intensity: GlassIntensity.medium,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CountryCoverImage(
                countryId: countryId,
                imageUrl: imageUrl,
                height: 96,
                width: 156,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: CountryFlagImage(countryId: countryId, size: 28),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  priceLabel,
                  style: AppTheme.priceStyle(
                    context,
                    fontSize: 12,
                    weight: FontWeight.w700,
                    color: AppColors.accent,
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

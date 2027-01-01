import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/country_catalog.dart';
import '../../data/region_catalog.dart';
import '../../l10n/app_localizations.dart';

class RegionMapCard extends StatelessWidget {
  const RegionMapCard({super.key, required this.region, required this.onTap});

  final RegionDestination region;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: region.colors,
            ),
            boxShadow: [
              BoxShadow(
                color: region.colors.first.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Positioned.fill(child: RegionArtwork(region: region)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        l10n.regionName(region.id),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF3A3A3A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.countriesCount(region.countryCount).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: const Color(
                            0xFF3A3A3A,
                          ).withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The region's map picture, filling the card or page header behind the texts.
class RegionArtwork extends StatelessWidget {
  const RegionArtwork({super.key, required this.region});

  final RegionDestination region;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      region.imageAsset,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
  }
}

class GlobalCoverageCard extends StatelessWidget {
  const GlobalCoverageCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          height: 228,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: const Color(0xFFFFEFC8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFEFC8).withValues(alpha: 0.7),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(
              children: [
                const Positioned.fill(child: GlobalArtwork()),
                Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.public_rounded,
                                  color: Color(0xFF3A3A3A),
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.global,
                                        style: const TextStyle(
                                          color: Color(0xFF3A3A3A),
                                          fontWeight: FontWeight.w800,
                                          fontSize: 22,
                                        ),
                                      ),
                                      Text(
                                        l10n.worldwideCoverage,
                                        style: TextStyle(
                                          color: const Color(
                                            0xFF3A3A3A,
                                          ).withValues(alpha: 0.72),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n
                                      .countriesCount(
                                        catalogCountryCodes.length,
                                      )
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    letterSpacing: 0.3,
                                    color: Color(0xFF3A3A3A),
                                  ),
                                ),
                                Text(
                                  l10n.stayConnectedAnywhere,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(
                                      0xFF3A3A3A,
                                    ).withValues(alpha: 0.62),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.goGlobal,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: Color(0xFF3A3A3A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The globe sits in the right half of the picture, so the texts stay on plain
/// color. In right-to-left languages the picture slides over, rather than being
/// mirrored, which would flip the continents.
class GlobalArtwork extends StatelessWidget {
  const GlobalArtwork({super.key});

  static const _aspectRatio = 1700 / 1080;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final width = math.max(size.width, size.height * _aspectRatio);
        return Stack(
          children: [
            Positioned(
              right: rtl ? size.width - width * 0.62 : 0,
              top: (size.height - width / _aspectRatio) / 2,
              width: width,
              height: width / _aspectRatio,
              child: Image.asset(
                'assets/images/global_coverage.png',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

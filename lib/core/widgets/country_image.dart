import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Country cover / flag image loaded from CDN (flagcdn + Unsplash).
class CountryCoverImage extends StatelessWidget {
  const CountryCoverImage({
    super.key,
    required this.countryId,
    required this.imageUrl,
    this.borderRadius,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  final String countryId;
  final String imageUrl;
  final BorderRadius? borderRadius;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(16);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: height,
        width: width,
        child: imageUrl.trim().isEmpty
            ? _DefaultCover(countryId: countryId)
            : Image.network(
                imageUrl,
                fit: fit,
                errorBuilder: (_, _, _) => _DefaultCover(countryId: countryId),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _DefaultCover(countryId: countryId);
                },
              ),
      ),
    );
  }
}

class CountryFlagImage extends StatelessWidget {
  const CountryFlagImage({
    super.key,
    required this.countryId,
    this.size = 40,
    this.borderRadius,
  });

  final String countryId;
  final double size;
  final BorderRadius? borderRadius;

  static const _flagZoom = 1.6;

  static String flagUrl(String id) {
    const special = {
      'eu': 'EU',
      'as': 'UN',
      'gl': 'UN',
    };
    final raw = id.trim();
    final code = special[raw.toLowerCase()] ??
        (raw.contains(',') ? raw.split(',').first.trim() : raw);
    return 'https://flagsapi.com/${code.toUpperCase()}/flat/64.png';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(12);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        flagUrl(countryId),
        fit: BoxFit.cover,
        // The source is a square with empty space above and below the flag.
        // Zoom in so the flag itself fills the shape.
        frameBuilder: (_, child, _, _) =>
            Transform.scale(scale: _flagZoom, child: child),
        errorBuilder: (_, _, _) => ColoredBox(
          color: isDark ? AppColors.darkBg : AppColors.lightBg,
          child: Center(
            child: Text(
              countryId.toUpperCase(),
              style: TextStyle(
                fontSize: size * 0.28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DefaultCover extends StatelessWidget {
  const _DefaultCover({required this.countryId});

  final String countryId;

  static const asset = 'assets/images/home_sky_clouds.png';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.sky),
        Image.asset(
          asset,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.brandGradient),
          ),
        ),
        if (countryId.isNotEmpty)
          ColoredBox(
            color: Colors.black.withValues(alpha: 0.18),
            child: Center(
              child: Text(
                countryId.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

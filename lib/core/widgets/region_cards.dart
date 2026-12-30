import 'package:flutter/material.dart';

import '../../data/country_catalog.dart';
import '../../data/region_catalog.dart';

class RegionMapCard extends StatelessWidget {
  const RegionMapCard({
    super.key,
    required this.region,
    required this.onTap,
  });

  final RegionDestination region;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ContinentPainter(region.continent),
                  ),
                ),
                if (region.continent == ContinentId.asia)
                  const Positioned.fill(child: _StarDust()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        region.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF3A3A3A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${region.countryCount} COUNTRIES',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: const Color(0xFF3A3A3A).withValues(alpha: 0.55),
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

/// The region card's colors and continent shape as a full-width backdrop.
class RegionArtwork extends StatelessWidget {
  const RegionArtwork({super.key, required this.region});

  final RegionDestination region;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: region.colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Same proportions as the card, so the continent isn't stretched.
          Center(
            child: AspectRatio(
              aspectRatio: 1.02,
              child: CustomPaint(painter: _ContinentPainter(region.continent)),
            ),
          ),
          if (region.continent == ContinentId.asia) const _StarDust(),
        ],
      ),
    );
  }
}

class GlobalCoverageCard extends StatelessWidget {
  const GlobalCoverageCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          height: 228,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFE4EC),
                Color(0xFFE8D6F4),
                Color(0xFFD5E8F8),
                Color(0xFFFFF0D8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD5E8F8).withValues(alpha: 0.7),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      const Positioned.fill(child: _DottedWorld()),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.public_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Global',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 22,
                                  ),
                                ),
                                Text(
                                  'World Wide Coverage',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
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
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${catalogCountryCodes.length} COUNTRIES',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                letterSpacing: 0.3,
                                color: Color(0xFF3A3A3A),
                              ),
                            ),
                            Text(
                              'Stay connected. Anywhere.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3A3A3A)
                                    .withValues(alpha: 0.62),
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
                        child: const Text(
                          'Go Global',
                          style: TextStyle(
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
          ),
        ),
      ),
    );
  }
}

class _StarDust extends StatelessWidget {
  const _StarDust();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StarPainter());
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.7);
    const spots = [
      Offset(0.72, 0.18),
      Offset(0.84, 0.32),
      Offset(0.18, 0.22),
      Offset(0.62, 0.58),
    ];
    for (final spot in spots) {
      canvas.drawCircle(
        Offset(spot.dx * size.width, spot.dy * size.height),
        1.6,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DottedWorld extends StatelessWidget {
  const _DottedWorld();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DottedWorldPainter());
  }
}

class _DottedWorldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    const cols = 28;
    const rows = 16;
    final dx = size.width / cols;
    final dy = size.height / rows;
    for (var x = 0; x < cols; x++) {
      for (var y = 0; y < rows; y++) {
        final nx = x / cols;
        final ny = y / rows;
        if (_inWorld(nx, ny)) {
          canvas.drawCircle(Offset((x + 0.5) * dx, (y + 0.5) * dy), 1.15, paint);
        }
      }
    }
  }

  bool _inWorld(double x, double y) {
    final americas = Offset(x - 0.28, y - 0.48).distance < 0.18;
    final europe = Offset(x - 0.52, y - 0.36).distance < 0.10;
    final africa = Offset(x - 0.54, y - 0.58).distance < 0.12;
    final asia = Offset(x - 0.72, y - 0.40).distance < 0.16;
    final oceania = Offset(x - 0.82, y - 0.70).distance < 0.07;
    return americas || europe || africa || asia || oceania;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ContinentPainter extends CustomPainter {
  const _ContinentPainter(this.continent);

  final ContinentId continent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..style = PaintingStyle.fill;
    final path = _path(size);
    canvas.drawPath(path, paint);
  }

  Path _path(Size size) {
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);
    final path = Path();

    void poly(List<Offset> points) {
      path.moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      path.close();
    }

    switch (continent) {
      case ContinentId.europe:
        poly([
          p(0.28, 0.22),
          p(0.36, 0.18),
          p(0.42, 0.26),
          p(0.50, 0.20),
          p(0.58, 0.28),
          p(0.70, 0.24),
          p(0.78, 0.36),
          p(0.72, 0.48),
          p(0.78, 0.62),
          p(0.64, 0.70),
          p(0.52, 0.58),
          p(0.40, 0.66),
          p(0.30, 0.52),
          p(0.22, 0.44),
        ]);
        poly([
          p(0.18, 0.30),
          p(0.26, 0.28),
          p(0.24, 0.40),
          p(0.16, 0.38),
        ]);
      case ContinentId.northAmerica:
        poly([
          p(0.22, 0.18),
          p(0.38, 0.14),
          p(0.52, 0.22),
          p(0.62, 0.18),
          p(0.70, 0.30),
          p(0.58, 0.42),
          p(0.62, 0.58),
          p(0.48, 0.72),
          p(0.40, 0.60),
          p(0.28, 0.68),
          p(0.22, 0.50),
          p(0.16, 0.36),
        ]);
        poly([
          p(0.34, 0.76),
          p(0.46, 0.78),
          p(0.40, 0.90),
          p(0.30, 0.86),
        ]);
      case ContinentId.middleEast:
        poly([
          p(0.18, 0.28),
          p(0.40, 0.22),
          p(0.58, 0.30),
          p(0.78, 0.26),
          p(0.86, 0.40),
          p(0.72, 0.50),
          p(0.62, 0.68),
          p(0.48, 0.72),
          p(0.38, 0.58),
          p(0.22, 0.52),
          p(0.14, 0.40),
        ]);
      case ContinentId.asia:
        poly([
          p(0.18, 0.28),
          p(0.36, 0.18),
          p(0.58, 0.22),
          p(0.78, 0.16),
          p(0.88, 0.32),
          p(0.80, 0.48),
          p(0.70, 0.62),
          p(0.52, 0.72),
          p(0.40, 0.58),
          p(0.28, 0.66),
          p(0.22, 0.48),
        ]);
      case ContinentId.southAmerica:
        poly([
          p(0.42, 0.16),
          p(0.58, 0.20),
          p(0.66, 0.36),
          p(0.60, 0.54),
          p(0.52, 0.78),
          p(0.40, 0.88),
          p(0.34, 0.70),
          p(0.30, 0.48),
          p(0.36, 0.30),
        ]);
      case ContinentId.africa:
        poly([
          p(0.38, 0.16),
          p(0.58, 0.20),
          p(0.70, 0.34),
          p(0.66, 0.56),
          p(0.58, 0.78),
          p(0.44, 0.88),
          p(0.34, 0.70),
          p(0.28, 0.48),
          p(0.30, 0.30),
        ]);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

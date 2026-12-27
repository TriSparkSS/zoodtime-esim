import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 16,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkBorder : Colors.grey.shade300,
      highlightColor: isDark ? AppColors.darkSurface : Colors.grey.shade100,
      child: Container(
        height: height,
        width: width ?? double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class PlanListSkeleton extends StatelessWidget {
  const PlanListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (i) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: ShimmerBox(height: 84, radius: 20),
        ),
      ),
    );
  }
}

class EsimCardSkeleton extends StatelessWidget {
  const EsimCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: ShimmerBox(height: 120, radius: 20),
    );
  }
}

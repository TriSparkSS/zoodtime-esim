import 'package:flutter/material.dart';

import '../../models/owned_esim.dart';
import '../theme/app_colors.dart';
import 'glass.dart';

class PillTag extends StatelessWidget {
  const PillTag({
    super.key,
    required this.label,
    this.color,
    this.backgroundColor,
    this.icon,
  });

  final String label;
  final Color? color;
  final Color? backgroundColor;
  final IconData? icon;

  factory PillTag.status(EsimStatus status, {required String label}) {
    final color = switch (status) {
      EsimStatus.active => AppColors.success,
      EsimStatus.expired => AppColors.error,
      EsimStatus.inactive => AppColors.warning,
    };
    return PillTag(
      label: label,
      color: color,
      backgroundColor: color.withValues(alpha: 0.18),
    );
  }

  factory PillTag.accent(String label) {
    return PillTag(
      label: label,
      color: AppColors.accent,
      backgroundColor: AppColors.accent.withValues(alpha: 0.16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AppColors.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassPanel(
      borderRadius: 999,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      intensity: GlassIntensity.soft,
      blur: false,
      gradient: LinearGradient(
        colors: [
          (backgroundColor ?? fg.withValues(alpha: 0.16)),
          Colors.white.withValues(alpha: isDark ? 0.06 : 0.35),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

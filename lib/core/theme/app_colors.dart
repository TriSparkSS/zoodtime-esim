import 'package:flutter/material.dart';

/// Sky-blue eSIMo palette matching the product screens.
abstract final class AppColors {
  static const Color primary = Color(0xFF3BA9E8);
  static const Color primaryLight = Color(0xFF4BB4F0);
  static const Color primaryDeep = Color(0xFF2B9FE0);
  static const Color sky = Color(0xFF3DAEF5);
  static const Color skySoft = Color(0xFFE8F5FC);
  static const Color skyMist = Color(0xFFF4FBFF);

  static const Color accent = Color(0xFFFFD54A);
  static const Color accentSoft = Color(0xFFFFF4C2);
  static const Color accentDeep = Color(0xFFF5C518);

  static const Color popular = Color(0xFF2E8DE8);
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  static const Color lightBg = Color(0xFFEAF6FD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0x1A1A3A5C);
  static const Color lightText = Color(0xFF1A2433);
  static const Color lightMuted = Color(0xFF6B7A8D);

  static const Color darkBg = Color(0xFF0A1220);
  static const Color darkSurface = Color(0x331A1F2E);
  static const Color darkBorder = Color(0x33FFFFFF);
  static const Color darkText = Color(0xFFF3F4F6);
  static const Color darkMuted = Color(0xFF9CA3AF);

  static Color glassFill(bool isDark, {double intensity = 0.55}) => isDark
      ? Colors.white.withValues(alpha: 0.06 + intensity * 0.06)
      : Colors.white.withValues(alpha: 0.72 + intensity * 0.2);

  static Color glassBorder(bool isDark) => isDark
      ? Colors.white.withValues(alpha: 0.14)
      : Colors.white.withValues(alpha: 0.9);

  static Color glassHighlight(bool isDark) => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.95);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2B9FE0), Color(0xFF4BB4F0), Color(0xFF7EC8F5)],
  );

  static const LinearGradient walletGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E8AD4), Color(0xFF4BB4F0), Color(0xFF7ED0F8)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD54A), Color(0xFFFFC107)],
  );

  static const LinearGradient promoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE082), Color(0xFFFFB4C8)],
  );

  static const LinearGradient ambientLight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3DAEF5),
      Color(0xFF3DAEF5),
      Color(0xFF6EC8F5),
    ],
    stops: [0.0, 0.34, 1.0],
  );

  static const LinearGradient ambientDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0B3A5C),
      Color(0xFF0C2740),
      Color(0xFF0A1624),
      Color(0xFF080E16),
    ],
    stops: [0.0, 0.22, 0.55, 1.0],
  );

  static Color cardFill(bool isDark) =>
      isDark ? const Color(0xFF1A2433) : Colors.white;

  static Color cardShadow(bool isDark) =>
      Colors.black.withValues(alpha: isDark ? 0.35 : 0.06);
}

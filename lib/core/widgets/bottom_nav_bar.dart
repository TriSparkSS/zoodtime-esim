import 'dart:ui';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'app_svg_icon.dart';

/// Compact floating pill with a sliding highlight (third-image style).
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final items = [
      _NavSpec(AppIcons.home, AppIcons.homeFilled, l10n.home),
      _NavSpec(AppIcons.esim, AppIcons.esimFilled, l10n.myEsims),
      _NavSpec(AppIcons.profile, AppIcons.profileFilled, l10n.profile),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(48, 0, 48, bottom > 8 ? bottom : 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.12),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xE62C2C2E)
                    : Colors.white.withValues(alpha: 0.94),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final slot = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        left: slot * currentIndex + 5,
                        top: 6,
                        bottom: 6,
                        width: slot - 10,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.16)
                                : AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: _IconTap(
                                spec: items[i],
                                selected: currentIndex == i,
                                isDark: isDark,
                                onTap: () => onTap(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSpec {
  const _NavSpec(this.icon, this.activeIcon, this.label);
  final String icon;
  final String activeIcon;
  final String label;
}

class _IconTap extends StatelessWidget {
  const _IconTap({
    required this.spec,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final _NavSpec spec;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? (isDark ? Colors.white : AppColors.primaryDeep)
        : (isDark ? Colors.white.withValues(alpha: 0.8) : AppColors.lightMuted);

    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Tooltip(
        message: spec.label,
        child: Center(
          child: AppSvgIcon(
            selected ? spec.activeIcon : spec.icon,
            size: selected ? 24 : 22,
            color: color,
          ),
        ),
      ),
    );
  }
}

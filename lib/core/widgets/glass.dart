import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum GlassIntensity { soft, medium, strong }

/// Frosted glass panel used across the app.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.margin,
    this.intensity = GlassIntensity.medium,
    this.blur = true,
    this.border = true,
    this.gradient,
    this.onTap,
    this.width,
    this.height,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final GlassIntensity intensity;
  final bool blur;
  final bool border;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  double get _sigma => switch (intensity) {
    GlassIntensity.soft => 10,
    GlassIntensity.medium => 16,
    GlassIntensity.strong => 24,
  };

  double get _fillBoost => switch (intensity) {
    GlassIntensity.soft => 0.35,
    GlassIntensity.medium => 0.55,
    GlassIntensity.strong => 0.75,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    Widget panel = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient:
            gradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.glassHighlight(isDark),
                AppColors.glassFill(isDark, intensity: _fillBoost),
              ],
            ),
        border: border
            ? Border.all(color: AppColors.glassBorder(isDark), width: 1.1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    if (blur) {
      panel = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _sigma, sigmaY: _sigma),
        child: panel,
      );
    }

    panel = ClipRRect(borderRadius: radius, child: panel);

    if (onTap != null) {
      panel = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(onTap: onTap, borderRadius: radius, child: panel),
      );
    }

    if (margin != null) {
      panel = Padding(padding: margin!, child: panel);
    }

    return panel;
  }
}

/// Plain theme backdrop for every screen except Home.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: isDark ? AppColors.darkBg : AppColors.lightBg,
      child: child,
    );
  }
}

/// Home-only sky photo. Other routes keep [GlassBackground].
class HomeSkyBackground extends StatelessWidget {
  const HomeSkyBackground({super.key, required this.child});

  static const asset = 'assets/images/home_sky_clouds.png';

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: isDark ? AppColors.darkBg : AppColors.sky),
        Positioned.fill(
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
          ),
        ),
        if (isDark)
          const Positioned.fill(child: ColoredBox(color: Color(0x990A1220))),
        child,
      ],
    );
  }
}

/// Plain pale-blue backdrop, for screens where text must stay easy to read.
class SoftSkyBackground extends StatelessWidget {
  const SoftSkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : null,
        gradient: isDark
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFC4EAFF),
                  Color(0xFFF7FCFF),
                  Color(0xFFD5EFFE),
                  Color(0xFFFFFFFF),
                ],
                stops: [0, 0.36, 0.78, 1],
              ),
      ),
      child: child,
    );
  }
}

/// Full-screen glass scaffold.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.extendBody = false,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool extendBody;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: extendBody,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: GlassBackground(child: body),
    );
  }
}

/// Circular glass icon button.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 42,
  });

  final Widget child;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 14,
      width: size,
      height: size,
      padding: EdgeInsets.zero,
      intensity: GlassIntensity.soft,
      onTap: onTap,
      child: Center(child: child),
    );
  }
}

/// Glass app bar for nested screens.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      leading: leading,
      title: title,
      actions: actions,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.25),
          ),
        ),
      ),
    );
  }
}

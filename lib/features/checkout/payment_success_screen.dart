import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/plan_filters.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/country.dart';

const _ink = Color(0xFF14233B);
const _blue = Color(0xFF0A5CFF);
const _paleBlueBorder = Color(0xFFC9E3FF);

class PaymentSuccessScreen extends ConsumerWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final esimId =
        GoRouterState.of(context).uri.queryParameters['esimId'] ?? 'demo';
    final purchase = _purchase(ref, l10n, esimId);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FBFF),
        body: Stack(
          children: [
            const Positioned.fill(child: _Sky()),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 36, 24, 20),
                      child: Column(
                        children: [
                          const _SuccessMark(),
                          const SizedBox(height: 28),
                          Text(
                            l10n.esimReady,
                            textAlign: TextAlign.center,
                            style: AppTheme.boldStyle(
                              fontSize: 30,
                              height: 1.2,
                              letterSpacing: -0.4,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: Text(
                              l10n.esimReadyHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.44,
                                color: Color(0xFF34465F),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          if (purchase != null) ...[
                            _PurchaseCard(purchase: purchase),
                            const SizedBox(height: 12),
                          ],
                          const _WifiNote(),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: Column(
                      children: [
                        _InstallButton(
                          label: l10n.installNow,
                          onPressed: () => context.go('/install/$esimId'),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton(
                            onPressed: () => context.go('/esims'),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0A4FD0),
                              side: const BorderSide(
                                color: _paleBlueBorder,
                                width: 2,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              l10n.goToMyEsims,
                              style: AppTheme.boldStyle(
                                fontSize: 16,
                                weight: FontWeight.w700,
                                color: const Color(0xFF0A4FD0),
                              ),
                            ),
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
    );
  }
}

/// What was bought. [code] is null for plans covering several countries.
typedef _Purchase = ({String? code, String title, String details});

_Purchase? _purchase(WidgetRef ref, AppLocalizations l10n, String esimId) {
  String details(double gb, int days) =>
      '${Formatters.dataAmount(gb)} · ${l10n.days(days)} · ${l10n.dataOnlyPlan}';

  final selection = ref.watch(checkoutSelectionProvider);
  if (selection != null) {
    final plan = selection.plan;
    // Regional and global plans are opened through one of their countries, so
    // that country's name would be wrong here.
    final title = switch (plan.scope) {
      PlanScope.local => selection.country.displayName(
          l10n.countryName(selection.country.id),
        ),
      PlanScope.global => l10n.global,
      PlanScope.regional => switch (regionForPlan(plan)) {
          final region? => l10n.regionName(region.id),
          null => l10n.planName(plan.name),
        },
    };
    return (
      code: plan.scope == PlanScope.local ? selection.country.id : null,
      title: title,
      details: details(plan.dataGb, plan.validityDays),
    );
  }

  final esim =
      ref.watch(ownedEsimsProvider).where((e) => e.id == esimId).firstOrNull;
  if (esim == null) return null;
  return (
    code: esim.countryId,
    title: l10n.placeName(esim.countryName),
    details: details(esim.dataTotalGb, esim.daysRemaining),
  );
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({required this.purchase});

  final _Purchase purchase;

  @override
  Widget build(BuildContext context) {
    final code = purchase.code;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F143C78),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_blue, Color(0xFF00C8E8)],
              ),
            ),
            child: code == null || code.length != 2
                ? const Icon(Icons.public_rounded, color: Colors.white)
                : Text(
                    code.toUpperCase(),
                    style: AppTheme.boldStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  purchase.title,
                  style: AppTheme.boldStyle(
                    fontSize: 18,
                    height: 1.33,
                    color: _ink,
                  ),
                ),
                Text(
                  purchase.details,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.43,
                    color: Color(0xFF52647D),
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

class _WifiNote extends StatelessWidget {
  const _WifiNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _paleBlueBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_rounded, color: _blue, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context).connectWifiBeforeInstall,
              style: const TextStyle(
                fontSize: 14,
                height: 1.43,
                color: Color(0xFF1F3A5F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InstallButton extends StatelessWidget {
  const _InstallButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: LinearGradient(colors: [_blue, Color(0xFF0A84FF)]),
        shadows: [
          BoxShadow(
            color: Color(0x590A5CFF),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton.icon(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.qr_code_2_rounded, size: 24),
          label: Text(
            label,
            style: AppTheme.boldStyle(
              fontSize: 18,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Blue-to-white sky with two simple clouds.
class _Sky extends StatelessWidget {
  const _Sky();

  static Widget _puff(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6DB6F5),
            Color(0xFFBFE0FA),
            Color(0xFFEAF5FF),
            Color(0xFFF8FBFF),
          ],
          stops: [0, 0.38, 0.7, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -50,
            top: 84,
            width: 170,
            height: 74,
            child: Opacity(
              opacity: 0.75,
              child: Stack(
                children: [
                  Positioned(left: 0, top: 26, child: _puff(170, 48)),
                  Positioned(left: 48, top: 0, child: _puff(70, 70)),
                  Positioned(left: 102, top: 12, child: _puff(56, 56)),
                ],
              ),
            ),
          ),
          Positioned(
            right: -60,
            top: 222,
            width: 182,
            height: 78,
            child: Opacity(
              opacity: 0.7,
              child: Stack(
                children: [
                  Positioned(right: 0, top: 28, child: _puff(180, 50)),
                  Positioned(right: 110, top: 0, child: _puff(72, 72)),
                  Positioned(right: 56, top: 14, child: _puff(56, 56)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green check that pops in, with a ring and a small burst of dots.
class _SuccessMark extends StatefulWidget {
  const _SuccessMark();

  @override
  State<_SuccessMark> createState() => _SuccessMarkState();
}

class _SuccessMarkState extends State<_SuccessMark>
    with SingleTickerProviderStateMixin {
  static const _totalMs = 2500;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _totalMs),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          size: const Size.square(108),
          painter: _SuccessPainter(_controller.value * _totalMs),
        ),
      ),
    );
  }
}

class _SuccessPainter extends CustomPainter {
  const _SuccessPainter(this.ms);

  final double ms;

  static const _dots = [
    Color(0xFF0A5CFF),
    Color(0xFFFFC83D),
    Color(0xFF00C8E8),
    Color(0xFFFF7AA8),
    Color(0xFF8A6FF0),
    Color(0xFF22C27A),
  ];

  /// Progress from 0 to 1 of a part that starts at [start] milliseconds.
  double _part(double start, double length) =>
      ((ms - start) / length).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    for (final start in const [300.0, 1400.0]) {
      final t = _part(start, 1100);
      if (t <= 0 || t >= 1) continue;
      final eased = Curves.easeOut.transform(t);
      canvas.drawCircle(
        center,
        radius * (0.9 + 0.9 * eased),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF22C27A)
              .withValues(alpha: 0.55 * (1 - eased)),
      );
    }

    final burst = _part(500, 900);
    if (burst > 0 && burst < 1) {
      final eased = Curves.easeOut.transform(burst);
      for (var i = 0; i < _dots.length; i++) {
        canvas.drawCircle(
          center + Offset.fromDirection(-math.pi / 2 + i * math.pi / 3, 78 * eased),
          4.5 * (0.3 + 0.7 * eased),
          Paint()..color = _dots[i].withValues(alpha: 1 - eased),
        );
      }
    }

    final pop = _part(0, 700);
    if (pop <= 0) return;
    final rise = Curves.easeOut.transform((pop / 0.65).clamp(0.0, 1.0));
    final scale = pop < 0.65
        ? 0.4 + 0.7 * rise
        : 1.1 - 0.1 * Curves.easeOut.transform((pop - 0.65) / 0.35);
    final circle = Rect.fromCircle(center: center, radius: radius * scale);
    canvas.drawCircle(
      center + Offset(0, 16 * scale),
      radius * scale,
      Paint()
        ..color = const Color(0xFF12A15F).withValues(alpha: 0.35 * rise)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      center,
      radius * scale,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3DDC97).withValues(alpha: rise),
            const Color(0xFF12A15F).withValues(alpha: rise),
          ],
        ).createShader(circle),
    );

    final draw = Curves.easeOut.transform(_part(450, 450));
    if (draw <= 0) return;
    // The check is drawn on a 24-unit grid shown 56 points wide.
    Offset at(double x, double y) =>
        center + Offset(x - 12, y - 12) * (56 / 24) * scale;
    final start = at(5, 12.5), corner = at(9.5, 17), end = at(19, 7.5);
    final check = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(end.dx, end.dy);
    final metric = check.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SuccessPainter oldDelegate) => oldDelegate.ms != ms;
}

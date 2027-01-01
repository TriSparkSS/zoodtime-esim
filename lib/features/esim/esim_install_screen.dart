import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/native_esim_installer.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class EsimInstallScreen extends ConsumerStatefulWidget {
  const EsimInstallScreen({super.key, required this.esimId});

  final String esimId;

  @override
  ConsumerState<EsimInstallScreen> createState() => _EsimInstallScreenState();
}

class _EsimInstallScreenState extends ConsumerState<EsimInstallScreen> {
  bool _manualExpanded = true;
  bool _directSupported = false;
  bool _forceQr = false;
  bool _installing = false;

  static const _navy = Color(0xFF0B1E3D);
  static const _muted = Color(0xFF8A97A8);
  static const _page = Color(0xFFEEF3FB);
  static const _grad = LinearGradient(
    colors: [Color(0xFF064ADD), Color(0xFF04BFF4)],
  );

  @override
  void initState() {
    super.initState();
    NativeEsimInstaller.canInstallDirectly().then((supported) {
      if (mounted) setState(() => _directSupported = supported);
    });
  }

  Future<void> _installDirectly(String activationCode, AppLocalizations l10n) async {
    if (_installing) return;
    setState(() => _installing = true);
    try {
      await NativeEsimInstaller.install(activationCode);
      if (!mounted) return;
      final esim = ref
          .read(ownedEsimsProvider)
          .where((e) => e.id == widget.esimId)
          .firstOrNull;
      if (esim != null) {
        ref.read(ownedEsimsProvider.notifier).markActive(esim.id);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.esimMarkedInstalled)),
      );
      context.go('/esims');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _installing = false;
        _forceQr = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.directInstallFailed)),
      );
    }
  }

  void _copyValue(String value, AppLocalizations l10n) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.copiedToClipboard)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esims = ref.watch(ownedEsimsProvider);
    final esim = esims.where((e) => e.id == widget.esimId).firstOrNull;
    final l10n = AppLocalizations.of(context);
    final lpa = esim?.activationCode ?? '';
    final activation = lpa.isNotEmpty
        ? lpa
        : (esim != null && esim.activationUrl.isNotEmpty
            ? esim.activationUrl
            : 'https://p.qrsim.net/${widget.esimId}');
    final iccid = esim != null && esim.iccid.isNotEmpty
        ? esim.iccid
        : 'ESI-${widget.esimId.hashCode.abs()}';
    final showDirect = _directSupported && lpa.isNotEmpty && !_forceQr;

    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: CustomScrollView(
          // Moves only when the content really doesn't fit the screen.
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _BackBtn(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/esims');
                    }
                  },
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.installEsimTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: -0.2,
                      color: _navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (showDirect) ...[
              Text(
                l10n.installEsimDirectHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _grad,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: FilledButton(
                    onPressed: _installing
                        ? null
                        : () => _installDirectly(lpa, l10n),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _installing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.installEsimDirect,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => setState(() => _forceQr = true),
                child: Text(
                  l10n.showQrInstead,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF064ADD),
                  ),
                ),
              ),
            ] else ...[
            // The QR code takes the height the rest leaves free, so the whole
            // page fits the screen.
            Expanded(child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: _grad,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 130,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 230),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: esim != null && esim.qrCodeUrl.isNotEmpty
                                  ? Image.network(
                                      esim.qrCodeUrl,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => CustomPaint(
                                        painter: _MockQrPainter(),
                                      ),
                                    )
                                  : CustomPaint(painter: _MockQrPainter()),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.scanWithDeviceCamera,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.scanQrPath,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5EDF9)),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () =>
                        setState(() => _manualExpanded = !_manualExpanded),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                      child: Row(
                        children: [
                          const Icon(Icons.list_alt_rounded, color: _navy),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.installManually,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                                color: _navy,
                              ),
                            ),
                          ),
                          Icon(
                            _manualExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: _muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_manualExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                      child: Column(
                        children: [
                          _Step(n: 1, text: l10n.manualStep1),
                          _Step(n: 2, text: l10n.manualStep2),
                          _Step(n: 3, text: l10n.manualStep3),
                          _CopyStep(
                            n: 4,
                            label: l10n.activationCodeLabel,
                            value: activation,
                            onCopy: () => _copyValue(activation, l10n),
                          ),
                          _CopyStep(
                            n: 5,
                            label: l10n.iccidLabel,
                            value: iccid,
                            onCopy: () => _copyValue(iccid, l10n),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3E2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFB9770E),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.installWarning,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF92570A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: _grad,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: FilledButton(
                  onPressed: () {
                    if (esim != null) {
                      ref.read(ownedEsimsProvider.notifier).markActive(esim.id);
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.esimMarkedInstalled)),
                    );
                    context.go('/esims');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    l10n.iveInstalledEsim,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              height: 46,
              child: OutlinedButton(
                onPressed: () => context.go('/esims'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: Color(0xFFDCE6F5)),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                child: Text(l10n.doThisLater),
              ),
            ),
          ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackBtn extends StatelessWidget {
  const _BackBtn({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDCE6F5)),
        ),
        child: const Icon(Icons.chevron_left_rounded, color: Color(0xFF0B1E3D)),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Badge(n: n),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: Color(0xFF0B1E3D),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyStep extends StatelessWidget {
  const _CopyStep({
    required this.n,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final int n;
  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          _Badge(n: n),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 3, 0, 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: Color(0xFF0B1E3D),
                          ),
                        ),
                        Text(
                          value,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            fontFamily: 'monospace',
                            color: Color(0xFF0B1E3D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onCopy,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 36,
                    ),
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: Color(0xFF064ADD),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.n});

  final int n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF064ADD), Color(0xFF04BFF4)],
        ),
      ),
      child: Text(
        '$n',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _MockQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0B1E3D);
    const cell = 10.0;
    for (var x = 0.0; x < size.width; x += cell) {
      for (var y = 0.0; y < size.height; y += cell) {
        if (((x + y) ~/ cell + (x * y).toInt()) % 3 == 0) {
          canvas.drawRect(Rect.fromLTWH(x, y, cell - 1, cell - 1), paint);
        }
      }
    }
    void corner(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, 40, 40), paint);
      canvas.drawRect(
        Rect.fromLTWH(ox + 8, oy + 8, 24, 24),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(Rect.fromLTWH(ox + 14, oy + 14, 12, 12), paint);
    }

    corner(8, 8);
    corner(size.width - 48, 8);
    corner(8, size.height - 48);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

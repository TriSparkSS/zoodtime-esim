import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../data/email_otp_service.dart';
import '../../data/firebase_auth_support.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with WidgetsBindingObserver {
  bool _busy = false;
  Timer? _resumeUnlock;
  final _email = TextEditingController();
  final _referral = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _email.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _resumeUnlock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _email.dispose();
    _referral.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_busy) return;
    _resumeUnlock?.cancel();
    _resumeUnlock = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      if (_busy && !ref.read(authStateProvider).isAuthenticated) {
        setState(() => _busy = false);
      }
    });
  }

  bool get _emailReady {
    final email = _email.text.trim();
    return email.contains('@') && email.contains('.');
  }

  String get _referralCode => _referral.text.trim();

  Future<void> _submitEmail() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!_emailReady) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.emailLabel)));
      return;
    }
    setState(() => _busy = true);
    try {
      await EmailOtpService.send(email);
      if (!mounted) return;
      await context.push(
        '/auth/otp',
        extra: {'email': email, 'referralCode': _referralCode},
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() => _runAuth(
    () => ref
        .read(authStateProvider.notifier)
        .loginWithGoogle(referralCode: _referralCode),
  );

  Future<void> _apple() => _runAuth(
    () => ref
        .read(authStateProvider.notifier)
        .loginWithApple(referralCode: _referralCode),
  );

  Future<void> _facebook() => _runAuth(
    () => ref
        .read(authStateProvider.notifier)
        .loginWithFacebook(referralCode: _referralCode),
  );

  Future<void> _runAuth(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      if (ref.read(authStateProvider).isAuthenticated) {
        context.go('/home');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      _resumeUnlock?.cancel();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastUsed = ref.watch(authStateProvider).lastProvider;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFF3DAEF5),
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/login_background.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x003DAEF5),
                    Color(0x663DAEF5),
                    Color(0xEEF4FBFF),
                    Color(0xFFF7FCFF),
                  ],
                  stops: [0.22, 0.42, 0.62, 1],
                ),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset),
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.attach_money_rounded,
                            size: 14,
                            color: Color(0xFF1A73E8),
                          ),
                          Text(
                            'USD',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              color: AppColors.lightText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.24),
                  Text(
                    l10n.welcomeToApp,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      height: 1.15,
                      shadows: [
                        Shadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SocialButton(
                    label: l10n.continueWithGoogle,
                    lastUsedLabel: l10n.lastUsed,
                    isLastUsed: lastUsed == 'google',
                    enabled: !_busy,
                    onPressed: _google,
                    leading: SvgPicture.asset(
                      'assets/icons/google_logo.svg',
                      width: 18,
                      height: 18,
                    ),
                  ),
                  if (isAppleLoginAvailable) ...[
                    const SizedBox(height: 8),
                    _SocialButton(
                      label: l10n.continueWithApple,
                      lastUsedLabel: l10n.lastUsed,
                      isLastUsed: lastUsed == 'apple',
                      enabled: !_busy,
                      onPressed: _apple,
                      leading: const _BrandMark(
                        background: Colors.black,
                        child: Icon(Icons.apple, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _SocialButton(
                    label: l10n.continueWithFacebook,
                    lastUsedLabel: l10n.lastUsed,
                    isLastUsed: lastUsed == 'facebook',
                    enabled: !_busy,
                    onPressed: _facebook,
                    leading: const _BrandMark(
                      background: Color(0xFF1877F2),
                      child: Text(
                        'f',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l10n.orDivider,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _AuthField(
                    controller: _email,
                    hint: l10n.emailLabel,
                    keyboardType: TextInputType.emailAddress,
                    icon: Icons.mail_outline_rounded,
                  ),
                  const SizedBox(height: 8),
                  _AuthField(
                    controller: _referral,
                    hint: l10n.referralCodeOptional,
                    textCapitalization: TextCapitalization.characters,
                    icon: Icons.card_giftcard_outlined,
                  ),
                  if (_emailReady) ...[
                    const SizedBox(height: 12),
                    _EmailMotionButton(
                      label: l10n.continueWithEmail,
                      lastUsedLabel: l10n.lastUsed,
                      isLastUsed:
                          lastUsed == 'email' || lastUsed == 'Email/Password',
                      busy: _busy,
                      onPressed: _submitEmail,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    l10n.authTerms,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.lightText.withValues(alpha: 0.62),
                      fontSize: 11,
                      height: 1.35,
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

class _EmailMotionButton extends StatefulWidget {
  const _EmailMotionButton({
    required this.label,
    required this.lastUsedLabel,
    required this.onPressed,
    this.isLastUsed = false,
    this.busy = false,
  });

  final String label;
  final String lastUsedLabel;
  final VoidCallback onPressed;
  final bool isLastUsed;
  final bool busy;

  @override
  State<_EmailMotionButton> createState() => _EmailMotionButtonState();
}

class _EmailMotionButtonState extends State<_EmailMotionButton>
    with TickerProviderStateMixin {
  late final AnimationController _flow;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _flow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _flow.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.86, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, appear, child) {
        return Opacity(
          opacity: appear.clamp(0.0, 1.0),
          child: Transform.scale(scale: appear, child: child),
        );
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([_flow, _pulse]),
        builder: (context, _) {
          final t = _flow.value;
          final glow = 0.28 + (_pulse.value * 0.42);
          final shift = (t * 2) - 0.5;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3BA9E8).withValues(alpha: glow),
                      blurRadius: 22,
                      spreadRadius: 1,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: const Color(
                        0xFFFFD54A,
                      ).withValues(alpha: glow * 0.55),
                      blurRadius: 16,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.busy ? null : widget.onPressed,
                    borderRadius: BorderRadius.circular(999),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: LinearGradient(
                          begin: Alignment(-1.4 + shift, -1),
                          end: Alignment(0.6 + shift, 1),
                          colors: const [
                            Color(0xFF1E88E5),
                            Color(0xFF42A5F5),
                            Color(0xFF7C4DFF),
                            Color(0xFFFF8A65),
                            Color(0xFFFFD54A),
                            Color(0xFF26C6DA),
                            Color(0xFF1E88E5),
                          ],
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment(-1.6 + (t * 3.2), 0),
                            child: Container(
                              width: 70,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0),
                                    Colors.white.withValues(alpha: 0.38),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: widget.busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.22,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.mail_rounded,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          widget.label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ),
                                      Transform.translate(
                                        offset: Offset(_pulse.value * 5 - 2, 0),
                                        child: const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                          size: 18,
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
              ),
              if (widget.isLastUsed)
                Positioned(
                  top: -10,
                  right: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.lastUsedLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onPressed,
    required this.lastUsedLabel,
    this.isLastUsed = false,
    this.enabled = true,
  });

  final String label;
  final Widget leading;
  final VoidCallback onPressed;
  final String lastUsedLabel;
  final bool isLastUsed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          elevation: 0,
          shadowColor: Colors.black12,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isLastUsed)
          Positioned(
            top: -8,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                lastUsedLabel,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: AppColors.lightText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.child, required this.background});

  final Widget child;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: child,
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: AppColors.lightText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: AppColors.lightMuted, size: 18),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
      ),
    );
  }
}

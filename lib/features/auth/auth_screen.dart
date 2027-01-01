import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_links.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/firebase_auth_support.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

const _cardMuted = Color(0xFF3B6378);
const _cardLine = Color(0x803B6378);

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
      ).showSnackBar(SnackBar(content: Text(l10n.errorInvalidEmail)));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(authStateProvider.notifier).sendEmailOtp(email);
      if (!mounted) return;
      await context.push(
        '/auth/otp',
        extra: {'email': email, 'referralCode': _referralCode},
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.messageFor(AppLocalizations.of(context)))));
    } catch (e) {
      debugPrint('AUTH ERROR: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).somethingWentWrong)));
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
      ).showSnackBar(SnackBar(content: Text(e.messageFor(AppLocalizations.of(context)))));
    } catch (e) {
      debugPrint('AUTH ERROR: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).somethingWentWrong)));
    } finally {
      _resumeUnlock?.cancel();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastUsed = ref.watch(authStateProvider).lastProvider;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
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
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    height: keyboardOpen
                        ? 16
                        : MediaQuery.sizeOf(context).height * 0.24,
                  ),
                  Text(
                    l10n.welcomeToApp,
                    textAlign: TextAlign.center,
                    style: AppTheme.boldStyle(
                      fontSize: 26,
                      height: 1.15,
                      color: Colors.white,
                    ).copyWith(
                      shadows: const [
                        Shadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    decoration: BoxDecoration(
                      color: const Color(0xEB97E0FF),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0x80D6F5FF)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x260A6FB8),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SocialButton(
                          label: l10n.continueWithGoogle,
                          isLastUsed: lastUsed == 'google',
                          enabled: !_busy,
                          onPressed: _google,
                          leading: SvgPicture.asset(
                            'assets/icons/google_logo.svg',
                            width: 21,
                            height: 21,
                          ),
                        ),
                        if (isAppleLoginAvailable) ...[
                          const SizedBox(height: 16),
                          _SocialButton(
                            label: l10n.continueWithApple,
                            isLastUsed: lastUsed == 'apple',
                            enabled: !_busy,
                            onPressed: _apple,
                            leading: const Icon(
                              Icons.apple,
                              color: Colors.black,
                              size: 25,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _SocialButton(
                          label: l10n.continueWithFacebook,
                          isLastUsed: lastUsed == 'facebook',
                          enabled: !_busy,
                          onPressed: _facebook,
                          leading: Text(
                            'f',
                            style: AppTheme.boldStyle(
                              fontSize: 27,
                              height: 1,
                              color: const Color(0xFF1877F2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Expanded(child: Divider(color: _cardLine)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                l10n.orDivider,
                                style: const TextStyle(
                                  color: _cardMuted,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider(color: _cardLine)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _WithLastUsed(
                          show: lastUsed == 'email' ||
                              lastUsed == 'Email/Password',
                          child: _AuthField(
                            controller: _email,
                            hint: l10n.emailLabel,
                            keyboardType: TextInputType.emailAddress,
                            icon: Icons.mail_outline_rounded,
                            onSubmitted: _busy ? null : _submitEmail,
                            trailing: _SendButton(
                              label: l10n.continueWithEmail,
                              busy: _busy,
                              onPressed: _emailReady ? _submitEmail : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _AuthField(
                          controller: _referral,
                          hint: l10n.referralCodeOptional,
                          textCapitalization: TextCapitalization.characters,
                          icon: Icons.card_giftcard_outlined,
                        ),
                        const SizedBox(height: 14),
                        const _TermsText(),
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

/// Round arrow inside the email field that sends the code.
class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;

  /// Null until the email looks complete.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ready = onPressed != null;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: ready || busy ? 1 : 0.35,
        child: IconButton(
          tooltip: label,
          onPressed: busy ? null : onPressed,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(42),
            minimumSize: const Size.square(42),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: const Color(0xFF14181C),
            disabledBackgroundColor: const Color(0xFF14181C),
          ),
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
        ),
      ),
    );
  }
}

/// Puts the yellow "Last used" label on the corner of a login option.
class _WithLastUsed extends StatelessWidget {
  const _WithLastUsed({required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (show)
          PositionedDirectional(
            top: -11,
            end: 22,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD21A),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppLocalizations.of(context).lastUsed,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onPressed,
    this.isLastUsed = false,
    this.enabled = true,
  });

  final String label;
  final Widget leading;
  final VoidCallback onPressed;
  final bool isLastUsed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return _WithLastUsed(
      show: isLastUsed,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 26, child: Center(child: leading)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.boldStyle(
                        fontSize: 15,
                        weight: FontWeight.w600,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
    this.trailing,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Widget? trailing;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: color, width: 1.2),
    );
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 15,
        color: AppColors.lightText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: _cardMuted),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.28),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: Icon(icon, color: _cardMuted, size: 22),
        ),
        suffixIcon: trailing,
        suffixIconConstraints: const BoxConstraints(),
        constraints: const BoxConstraints(minHeight: 50),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border(_cardLine),
        enabledBorder: border(_cardLine),
        focusedBorder: border(_cardMuted),
      ),
    );
  }
}

/// The consent sentence, with the two documents as links.
class _TermsText extends ConsumerStatefulWidget {
  const _TermsText();

  @override
  ConsumerState<_TermsText> createState() => _TermsTextState();
}

class _TermsTextState extends ConsumerState<_TermsText> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () =>
        openAppLink(AppLinks.terms(ref.read(localeProvider).apiCode));
  late final _privacy = TapGestureRecognizer()
    ..onTap = () =>
        openAppLink(AppLinks.privacy(ref.read(localeProvider).apiCode));

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = l10n.authTerms;
    final links = {
      l10n.authTermsLink: _terms,
      l10n.authPrivacyLink: _privacy,
    };
    final spans = <InlineSpan>[];
    var from = 0;
    for (final MapEntry(key: link, value: recognizer) in links.entries) {
      final at = text.indexOf(link, from);
      if (at < 0) continue;
      spans
        ..add(TextSpan(text: text.substring(from, at)))
        ..add(
          TextSpan(
            text: link,
            recognizer: recognizer,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        );
      from = at + link.length;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: const TextStyle(color: _cardMuted, fontSize: 12.5, height: 1.4),
    );
  }
}

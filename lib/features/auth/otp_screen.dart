import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../data/email_otp_service.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.email, this.referralCode = ''});

  final String email;
  final String referralCode;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  final _otpFocus = FocusNode();
  bool _loading = false;
  bool _resending = false;
  int _resendIn = 30;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _resendIn = 30;
    _startResendCooldown(notify: false);
    _otpController.addListener(_onOtpTick);
    _otpFocus.addListener(_onOtpTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.email.trim().isEmpty && mounted) {
        context.pop();
        return;
      }
      _otpFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.removeListener(_onOtpTick);
    _otpFocus.removeListener(_onOtpTick);
    _otpController.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _onOtpTick() {
    if (mounted) setState(() {});
  }

  String get _code => _otpController.text;

  void _startResendCooldown({bool notify = true}) {
    _resendTimer?.cancel();
    _resendIn = 30;
    if (notify && mounted) setState(() {});
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendIn <= 1) {
        timer.cancel();
        setState(() => _resendIn = 0);
        return;
      }
      setState(() => _resendIn -= 1);
    });
  }

  void _onOtpChanged(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits != value) {
      _otpController.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
      return;
    }
    if (digits.length == 6 && !_loading) {
      _otpFocus.unfocus();
      _verify();
    }
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    if (_loading) return;
    if (_code.length < 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.enterSixDigitCode)));
      _otpFocus.requestFocus();
      return;
    }
    _otpFocus.unfocus();
    setState(() => _loading = true);
    try {
      await EmailOtpService.verify(_code);
      final email = widget.email.trim();
      final name = email.split('@').first;
      if (widget.referralCode.trim().length >= 4) {
        recordReferralSignup(ref, widget.referralCode, name);
      }
      await ref
          .read(authStateProvider.notifier)
          .loginWithEmailOtp(
            email: email,
            name: name,
            referralCode: widget.referralCode,
          );
      if (!mounted) return;
      if (ref.read(authStateProvider).isAuthenticated) {
        context.go('/home');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final message = e.message == 'Invalid verification code.'
          ? l10n.invalidOtp
          : e.message == 'This code has expired. Request a new one.'
          ? l10n.otpExpired
          : e.displayMessage;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      _otpFocus.requestFocus();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
      _otpFocus.requestFocus();
    } finally {
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_resendIn > 0 || _resending || _loading) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _resending = true);
    try {
      await EmailOtpService.resend(widget.email);
      if (!mounted) return;
      _otpController.clear();
      _otpFocus.requestFocus();
      _startResendCooldown();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.otpResent)));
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
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: _loading ? null : () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.16),
                  Text(
                    l10n.enterVerificationCode,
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
                  const SizedBox(height: 10),
                  Text(
                    l10n.otpSentTo(widget.email),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _OtpBoxes(
                    code: _code,
                    focused: _otpFocus.hasFocus,
                    enabled: !_loading,
                    controller: _otpController,
                    focusNode: _otpFocus,
                    onChanged: _onOtpChanged,
                    onTap: () => _otpFocus.requestFocus(),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: (_resendIn > 0 || _resending || _loading)
                        ? null
                        : _resend,
                    child: _resending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _resendIn > 0
                                ? l10n.resendCodeIn(_resendIn)
                                : l10n.resendCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: _loading ? null : _verify,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryDeep,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              l10n.verifyOtp,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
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
    );
  }
}

class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.code,
    required this.focused,
    required this.enabled,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onTap,
  });

  final String code;
  final bool focused;
  final bool enabled;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                final filled = i < code.length;
                final active = focused && i == code.length.clamp(0, 5);
                return Container(
                  width: 48,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active ? AppColors.primary : Colors.transparent,
                      width: 1.4,
                    ),
                  ),
                  child: Text(
                    filled ? code[i] : '',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.lightText,
                    ),
                  ),
                );
              }),
            ),
            Positioned.fill(
              child: ExcludeSemantics(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: 6,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: const TextStyle(
                    color: Colors.transparent,
                    fontSize: 22,
                  ),
                  cursorColor: Colors.transparent,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    filled: true,
                    fillColor: Colors.transparent,
                  ),
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

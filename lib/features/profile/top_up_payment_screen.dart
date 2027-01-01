import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_exception.dart';
import '../../core/payments/top_up.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

const _checkInterval = Duration(seconds: 3);

/// Shows the payment options, opens Paysera's payment page, then waits until the
/// server confirms the payment.
class TopUpPaymentScreen extends ConsumerStatefulWidget {
  const TopUpPaymentScreen({super.key, required this.amount});

  final double amount;

  @override
  ConsumerState<TopUpPaymentScreen> createState() => _TopUpPaymentScreenState();
}

class _TopUpPaymentScreenState extends ConsumerState<TopUpPaymentScreen>
    with WidgetsBindingObserver {
  TopUp? _topUp;
  Timer? _timer;
  bool _optionChosen = false;
  bool _starting = false;
  bool _checking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  /// Every option opens the same Paysera page, which has the actual Apple Pay
  /// button and card form.
  void _chooseOption() {
    _optionChosen = true;
    _start();
  }

  /// Creates a new top-up on the server and opens its payment page.
  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    _timer?.cancel();

    if (!ref.read(authStateProvider).hasToken) {
      setState(() {
        _starting = false;
        _error = l10n.signInToAddMoney;
      });
      return;
    }

    setState(() {
      _starting = true;
      _error = null;
      _topUp = null;
    });

    try {
      final topUp =
          await ref.read(apiClientProvider).createTopUp(widget.amount);
      if (!mounted) return;
      setState(() {
        _starting = false;
        _topUp = topUp;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      // The server does not offer Paysera payments (yet).
      final unavailable = const [404, 405, 503].contains(e.statusCode);
      setState(() {
        _starting = false;
        _error = unavailable ? l10n.paymentComingSoon : e.messageFor(l10n);
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _error = l10n.paymentFailed;
      });
      return;
    }

    _timer = Timer.periodic(_checkInterval, (_) => _check());
    await _openPaymentPage();
  }

  Future<void> _openPaymentPage() async {
    final l10n = AppLocalizations.of(context);
    final url = _topUp?.paymentUrl;
    var opened = false;
    if (url != null) {
      try {
        opened = await launchUrl(url, mode: LaunchMode.inAppBrowserView);
      } catch (_) {
        opened = false;
      }
    }
    if (!mounted || _topUp?.status != TopUpStatus.pending) return;
    setState(() => _error = opened ? null : l10n.paymentPageNotOpened);
  }

  Future<void> _check() async {
    final topUp = _topUp;
    if (topUp == null || _checking || topUp.status != TopUpStatus.pending) {
      return;
    }
    _checking = true;
    try {
      final latest = await ref.read(apiClientProvider).topUp(topUp.id);
      // Ignore the answer if the user has started another payment meanwhile.
      if (!mounted || _topUp?.id != topUp.id) return;
      if (latest.status == TopUpStatus.pending) return;

      _timer?.cancel();
      setState(() {
        _topUp = latest;
        _error = null;
      });
      if (latest.status == TopUpStatus.paid) {
        ref.read(walletStateProvider.notifier).refresh().ignore();
      }
      await _closePaymentPage();
    } catch (_) {
      // No connection right now: the next check tries again.
    } finally {
      _checking = false;
    }
  }

  /// iOS only. On Android the user closes the page.
  Future<void> _closePaymentPage() async {
    if (await supportsCloseForLaunchMode(LaunchMode.inAppBrowserView)) {
      await closeInAppWebView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = Formatters.money(widget.amount);

    if (!_optionChosen) {
      return _PaymentOptions(amount: amount, onChosen: _chooseOption);
    }

    final status = _topUp?.status;

    final (IconData icon, Color color, String message) = switch (status) {
      TopUpStatus.paid => (
          Icons.check_circle_rounded,
          AppColors.success,
          l10n.moneyAdded(amount),
        ),
      TopUpStatus.cancelled => (
          Icons.cancel_rounded,
          AppColors.error,
          l10n.paymentCancelled,
        ),
      TopUpStatus.pending => (
          Icons.hourglass_top_rounded,
          AppColors.primary,
          l10n.waitingForPayment,
        ),
      null => (
          Icons.account_balance_wallet_rounded,
          AppColors.primary,
          _starting ? l10n.preparingPayment : '',
        ),
    };

    final (String label, VoidCallback? action) = switch (status) {
      TopUpStatus.paid => (l10n.done, () => Navigator.of(context).pop()),
      TopUpStatus.pending => (l10n.openPaymentPage, _openPaymentPage),
      _ => (l10n.tryAgain, _starting ? null : _start),
    };

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.addMoney), centerTitle: true),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Icon(icon, size: 72, color: color),
                          const SizedBox(height: 20),
                          Text(
                            amount,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 34,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15, height: 1.4),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (_starting || status == TopUpStatus.pending) ...[
                            const SizedBox(height: 24),
                            const SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.6,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: action,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.popular,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentOptions extends StatelessWidget {
  const _PaymentOptions({required this.amount, required this.onChosen});

  final String amount;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final platform = Theme.of(context).platform;
    final hasApplePay =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.addMoney), centerTitle: true),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              Text(
                amount,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 34,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.choosePaymentOption,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              if (hasApplePay) ...[
                _PaymentOption(
                  icon: Icons.apple,
                  color: Colors.black,
                  title: 'Apple Pay',
                  subtitle: l10n.applePayHint,
                  onTap: onChosen,
                ),
                const SizedBox(height: 12),
              ],
              _PaymentOption(
                icon: Icons.credit_card_rounded,
                color: AppColors.primaryDeep,
                title: l10n.cardPayment,
                subtitle: l10n.cardPaymentHint,
                onTap: onChosen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColors.cardFill(isDark),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

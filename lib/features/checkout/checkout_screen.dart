import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/esim_support_notice.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owned_esim.dart';

Future<void> showCheckoutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const CheckoutSheet(),
  );
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: const ColoredBox(
                color: Color(0x66000000),
                child: SizedBox.expand(),
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: CheckoutSheet(inModal: false),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key, this.inModal = true});

  final bool inModal;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  final _promoController = TextEditingController();
  bool _useBonus = false;
  bool _paying = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  double _bonusUsed(double price, double wallet) {
    if (!_useBonus || wallet <= 0) return 0;
    return wallet < price ? wallet : price;
  }

  double _gatewayAmount(double price, double wallet) {
    return (price - _bonusUsed(price, wallet)).clamp(0, double.infinity);
  }

  bool _coversFully(double price, double wallet) {
    return _useBonus && _gatewayAmount(price, wallet) <= 0.001;
  }

  void _close() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _applyPromo() async {
    final l10n = AppLocalizations.of(context);
    final selection = ref.read(checkoutSelectionProvider);
    if (selection == null) return;
    final code = _promoController.text.trim();
    if (code.isEmpty) return;

    final auth = ref.read(authStateProvider);
    if (auth.promoUsed) {
      _toast(l10n.promoAlreadyUsed);
      return;
    }

    try {
      final result = await ref.read(apiClientProvider).validatePromo(
            code: code,
            email: auth.user.email,
          );
      if (!result.valid) {
        _toast(result.reason ?? l10n.promoInvalid);
        return;
      }
      await ref.read(authStateProvider.notifier).markPromoUsed(
            bonusMb: result.bonusMb,
          );
      if (!mounted) return;
      ref.read(checkoutSelectionProvider.notifier).state =
          selection.copyWith(promoCode: code);
      _toast(
        result.bonusMb > 0
            ? l10n.promoAppliedBonus(result.bonusMb)
            : l10n.promoApplied,
      );
    } on ApiException catch (e) {
      _toast(e.messageFor(l10n));
    }
  }

  Future<bool> _completeGateway(double amount) async {
    if (amount <= 0.001) return true;
    if (!mounted) return false;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return mounted;
  }

  Future<void> _pay() async {
    final selection = ref.read(checkoutSelectionProvider);
    if (selection == null) return;

    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final price = selection.total;
    final wallet = ref.read(userProvider).cashbackBalance;
    final gatewayAmount = _gatewayAmount(price, wallet);
    final coversFully = _coversFully(price, wallet);

    setState(() => _paying = true);
    try {
      if (!coversFully && gatewayAmount > 0.001) {
        final paid = await _completeGateway(gatewayAmount);
        if (!paid) return;
        if (ref.read(authStateProvider).hasToken) {
          await ref.read(walletStateProvider.notifier).update(
                direction: 'credit',
                amount: gatewayAmount,
                localTitle: 'Card payment',
              );
        }
      }

      final auth = ref.read(authStateProvider);
      String esimId;
      if (auth.hasToken) {
        final created = await ref.read(apiClientProvider).createOrder(
              selection.plan.id,
            );
        await ref.read(walletStateProvider.notifier).refresh();
        await ref.read(ordersControllerProvider.notifier).refresh();
        esimId = created?.id ??
            ref.read(ownedEsimsProvider).firstOrNull?.id ??
            selection.plan.id;
      } else {
        esimId =
            'esim-${selection.country.id}-${DateTime.now().millisecondsSinceEpoch}';
        ref.read(ownedEsimsProvider.notifier).add(
              OwnedEsim(
                id: esimId,
                countryId: selection.country.id,
                countryName: selection.country.name,
                flag: selection.country.flag,
                planName: selection.plan.name,
                dataTotalGb: selection.plan.dataGb,
                dataUsedGb: 0,
                daysRemaining: selection.plan.validityDays,
                status: EsimStatus.inactive,
                activatedAt: DateTime.now(),
                packageCode: selection.plan.id,
                locale: ref.read(localeProvider).code,
              ),
            );
      }

      if (!mounted) return;
      setState(() => _paying = false);
      if (widget.inModal) _close();
      router.go('/payment-success?esimId=$esimId');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _paying = false);
      _toast(e.messageFor(l10n));
    } catch (_) {
      if (!mounted) return;
      setState(() => _paying = false);
      _toast(l10n.paymentFailed);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(checkoutSelectionProvider);
    final walletBalance = ref.watch(userProvider).cashbackBalance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final screenH = MediaQuery.sizeOf(context).height;
    final height = (screenH * 0.88).clamp(360.0, screenH - inset);

    if (selection == null) {
      return _SheetFrame(
        height: height,
        inset: inset,
        isDark: isDark,
        child: Center(child: Text(l10n.secureCheckout)),
      );
    }

    final price = selection.total;
    final bonusUsed = _bonusUsed(price, walletBalance);
    final gatewayAmount = _gatewayAmount(price, walletBalance);
    final coversFully = _coversFully(price, walletBalance);
    final shortfall = _useBonus && walletBalance > 0 && walletBalance < price;
    final fieldFill = isDark ? const Color(0xFF243044) : const Color(0xFFF4F7FB);

    return _SheetFrame(
      height: height,
      inset: inset,
      isDark: isDark,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.28)
                  : const Color(0xFFD0D7E2),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.secureCheckout,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _close,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                const EsimSupportNotice(
                  padding: EdgeInsets.only(bottom: 12),
                ),
                _SheetCard(
                  isDark: isDark,
                  child: Row(
                    children: [
                      CountryFlagImage(
                        countryId: selection.country.id,
                        size: 28,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selection.country.displayName(
                                l10n.countryName(selection.country.id),
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${Formatters.dataAmount(selection.plan.dataGb)} · ${l10n.days(selection.plan.validityDays)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Formatters.money(price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.applyPromoCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                _SheetCard(
                  isDark: isDark,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoController,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: l10n.enterCode,
                            filled: true,
                            fillColor: fieldFill,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          onPressed: _applyPromo,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryDeep,
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.35),
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(l10n.apply),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SheetCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.stars_rounded,
                              color: AppColors.primaryDeep,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.useBonusBalance,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  l10n.availableBalance(
                                    Formatters.money(walletBalance),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _useBonus,
                            activeThumbColor: AppColors.success,
                            onChanged: (v) => setState(() => _useBonus = v),
                          ),
                        ],
                      ),
                      if (coversFully) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.bonusCoversFull,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ] else if (shortfall) ...[
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.warning,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.bonusShortfall,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_useBonus && bonusUsed > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          '-${Formatters.money(bonusUsed)}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!coversFully) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _paying ? null : _pay,
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? Colors.white
                            : AppColors.lightText,
                        foregroundColor:
                            isDark ? AppColors.lightText : Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.apple, size: 22),
                      label: const Text(
                        'Apple Pay',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SheetCard(
                    isDark: isDark,
                    onTap: () => _toast(l10n.paymentComingSoon),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.credit_card_outlined,
                          color: AppColors.primaryDeep,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.addNewCard,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Theme.of(context).hintColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: AppColors.brandGradient,
                  ),
                  child: FilledButton(
                    onPressed: _paying ? null : _pay,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: _paying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                coversFully
                                    ? l10n.continueWithBonus
                                    : l10n.checkout,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                coversFully
                                    ? l10n.amountToPay(Formatters.money(0))
                                        .replaceAll('\n', ' · ')
                                    : l10n
                                        .amountToPay(
                                          Formatters.money(gatewayAmount),
                                        )
                                        .replaceAll('\n', ' · '),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.height,
    required this.inset,
    required this.isDark,
    required this.child,
  });

  final double height;
  final double inset;
  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: Material(
        color: Colors.transparent,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF152033) : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: false,
            body: child,
          ),
        ),
      ),
    );
  }
}

class _SheetCard extends StatelessWidget {
  const _SheetCard({
    required this.child,
    required this.isDark,
    this.onTap,
  });

  final Widget child;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2433) : const Color(0xFFF7FBFE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/payments/payment_gateway.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

const _presets = [5.0, 10.0, 20.0, 50.0];
const _minAmount = 1.0;
const _maxAmount = 500.0;

Future<void> showTopUpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _TopUpSheet(),
  );
}

class _TopUpSheet extends ConsumerStatefulWidget {
  const _TopUpSheet();

  @override
  ConsumerState<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends ConsumerState<_TopUpSheet> {
  final _controller = TextEditingController(text: '10');
  bool _busy = false;

  /// The card was charged but the wallet update failed. Paying again would
  /// charge twice, so the button stays off.
  bool _creditFailed = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_controller.text.replaceAll(',', '.')) ?? 0;

  bool get _valid => _amount >= _minAmount && _amount <= _maxAmount;

  Future<void> _pay() async {
    if (_busy || !_valid) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final wallet = ref.read(walletStateProvider.notifier);
    final gateway = ref.read(paymentGatewayProvider);
    final amount = _amount;

    setState(() {
      _busy = true;
      _error = null;
    });

    PaymentResult result;
    try {
      result = await gateway.pay(amount);
    } catch (_) {
      _stop(l10n.paymentFailed);
      return;
    }

    switch (result) {
      case PaymentResult.cancelled:
        _stop(null);
      case PaymentResult.unavailable:
        _stop(l10n.paymentComingSoon);
      case PaymentResult.paid:
        try {
          await wallet.update(
            direction: 'credit',
            amount: amount,
            localTitle: l10n.addMoney,
          );
        } catch (_) {
          _creditFailed = true;
          _stop(l10n.topUpNotCredited);
          return;
        }
        if (!mounted) return;
        // Unlock the sheet first: PopScope blocks closing while paying.
        setState(() => _busy = false);
        navigator.pop();
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.moneyAdded(Formatters.money(amount)))),
        );
    }
  }

  void _stop(String? error) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTest = ref.watch(paymentGatewayProvider).isTest;

    return PopScope(
      canPop: !_busy,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addMoney,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final preset in _presets) ...[
                  if (preset != _presets.first) const SizedBox(width: 8),
                  Expanded(
                    child: _PresetButton(
                      label: '\$${preset.toInt()}',
                      selected: _amount == preset,
                      onTap: _busy
                          ? null
                          : () => setState(() {
                                _controller.text = '${preset.toInt()}';
                                _error = null;
                              }),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              enabled: !_busy,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (previous, next) =>
                      RegExp(r'^\d{0,4}([.,]\d{0,2})?$').hasMatch(next.text)
                          ? next
                          : previous,
                ),
              ],
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixText: '\$ ',
                helperText: l10n.amountRange(
                  Formatters.money(_minAmount),
                  Formatters.money(_maxAmount),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (isTest) ...[
              const SizedBox(height: 12),
              Text(
                l10n.testPaymentNote,
                style: const TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _busy || !_valid || _creditFailed ? null : _pay,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.popular,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Text(
                        _valid
                            ? '${l10n.addMoney} · ${Formatters.money(_amount)}'
                            : l10n.addMoney,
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
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 46),
        backgroundColor: selected ? AppColors.popular : null,
        foregroundColor: selected ? Colors.white : AppColors.popular,
        side: const BorderSide(color: AppColors.popular),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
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

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet();

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  final _controller = TextEditingController(text: '10');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_controller.text.replaceAll(',', '.')) ?? 0;

  bool get _valid => _amount >= _minAmount && _amount <= _maxAmount;

  void _continue() {
    if (!_valid) return;
    final router = GoRouter.of(context);
    final amount = _amount.toStringAsFixed(2);
    Navigator.of(context).pop();
    router.push('/profile/wallet/pay?amount=$amount');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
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
                    onTap: () => setState(
                      () => _controller.text = '${preset.toInt()}',
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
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
            onChanged: (_) => setState(() {}),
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
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _valid ? _continue : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.popular,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: Text(
                _valid
                    ? '${l10n.continueToPayment} · ${Formatters.money(_amount)}'
                    : l10n.continueToPayment,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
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
  final VoidCallback onTap;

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

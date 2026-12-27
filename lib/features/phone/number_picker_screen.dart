import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/providers.dart';

class NumberPickerScreen extends ConsumerStatefulWidget {
  const NumberPickerScreen({super.key});

  @override
  ConsumerState<NumberPickerScreen> createState() => _NumberPickerScreenState();
}

class _NumberPickerScreenState extends ConsumerState<NumberPickerScreen> {
  String? _selected;
  String _countryFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final numbers = ref.watch(availableNumbersProvider);
    final countries = ['All', ...{for (final n in numbers) n.countryCode}];
    final filtered = _countryFilter == 'All'
        ? numbers
        : numbers.where((n) => n.countryCode == _countryFilter).toList();
    final selected =
        filtered.where((n) => n.number == _selected).firstOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Choose a number')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: countries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final c = countries[i];
                final selected = c == _countryFilter;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _countryFilter = c;
                    _selected = null;
                  }),
                  selectedColor: AppColors.accent.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.accent : null,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final n = filtered[i];
                final isSelected = n.number == _selected;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () => setState(() => _selected = n.number),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.accent
                            : Theme.of(context).dividerColor,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    leading: Text(n.flag, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      Formatters.phonePretty(n.number),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(n.countryName),
                    trailing: Text(
                      '${Formatters.money(n.monthlyPrice)}/mo',
                      style: AppTheme.priceStyle(context, fontSize: 14),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: PrimaryButton(
              label: selected == null
                  ? 'Select a number'
                  : 'Get number · ${Formatters.money(selected.monthlyPrice)}/mo',
              onPressed: selected == null
                  ? null
                  : () {
                      ref.read(voipNumberProvider.notifier).state = selected;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Number ${Formatters.phonePretty(selected.number)} activated',
                          ),
                        ),
                      );
                      context.go('/phone');
                    },
            ),
          ),
          SizedBox(height: 100,)
        ],
      ),
    );
  }
}

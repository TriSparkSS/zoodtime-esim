import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/esim_support_notice.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/region_cards.dart';
import '../../data/plan_filters.dart';
import '../../data/providers.dart';
import '../../data/region_catalog.dart';
import '../../l10n/app_localizations.dart';
import '../../models/country.dart';
import '../checkout/checkout_screen.dart';

class CountryDetailScreen extends ConsumerStatefulWidget {
  const CountryDetailScreen({
    super.key,
    required this.countryId,
    this.packageScope = PlanScope.local,
    this.regionId,
  });

  final String countryId;
  final PlanScope packageScope;
  final String? regionId;

  @override
  ConsumerState<CountryDetailScreen> createState() =>
      _CountryDetailScreenState();
}

class _CountryDetailScreenState extends ConsumerState<CountryDetailScreen> {
  int? _selectedDays;
  double? _selectedGb;

  bool _sameData(double a, double b) => (a - b).abs() < 0.0005;

  List<double> _uniqueAmounts(List<DataPlan> plans) {
    final amounts = <double>[];
    for (final plan in plans) {
      if (!amounts.any((gb) => _sameData(gb, plan.dataGb))) {
        amounts.add(plan.dataGb);
      }
    }
    amounts.sort();
    return amounts;
  }

  DataPlan? _planFor({
    required List<DataPlan> plans,
    required double dataGb,
    required int days,
  }) {
    final matches = [
      for (final plan in plans)
        if (_sameData(plan.dataGb, dataGb) && plan.validityDays == days) plan,
    ];
    if (matches.isEmpty) return null;
    // Regional and global duplicates can differ in coverage, so price alone
    // can't choose between them; keep the API's order there.
    if (widget.packageScope != PlanScope.local) return matches.first;
    return matches.reduce((a, b) => b.price < a.price ? b : a);
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countriesProvider);
    if (countries.isEmpty) {
      return const HomeSkyBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final country = countries.firstWhere(
      (c) => c.id == widget.countryId,
      orElse: () => countries.first,
    );
    final plansAsync = ref.watch(packagesProvider(country.id));
    final plans = filterPlansForBrowse(
      plans: plansAsync.valueOrNull ?? const <DataPlan>[],
      scope: widget.packageScope,
      regionId: widget.regionId,
    );
    final loading = plansAsync.isLoading && plans.isEmpty;
    final l10n = AppLocalizations.of(context);
    final region = widget.regionId == null
        ? null
        : regionalDestinations
            .where((item) => item.id == widget.regionId)
            .firstOrNull;
    final title = widget.packageScope == PlanScope.global
        ? l10n.global
        : region != null
            ? l10n.regionName(region.id)
            : country.displayName(l10n.countryName(country.id));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dataAmounts = _uniqueAmounts(plans);
    final selectedData = dataAmounts.any(
          (gb) => _selectedGb != null && _sameData(gb, _selectedGb!),
        )
        ? _selectedGb!
        : dataAmounts.firstOrNull;
    final daysForSelected = <int>{
      for (final plan in plans)
        if (selectedData != null && _sameData(plan.dataGb, selectedData))
          plan.validityDays,
    };
    final allDays = plans.map((p) => p.validityDays).toSet().toList()..sort();
    final selectedDays =
        (_selectedDays != null && daysForSelected.contains(_selectedDays))
            ? _selectedDays!
            : (daysForSelected.toList()..sort()).firstOrNull;
    final selected = selectedData == null || selectedDays == null
        ? null
        : _planFor(
            plans: plans,
            dataGb: selectedData,
            days: selectedDays,
          );

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _DetailHeader(
                      country: country,
                      region: widget.packageScope == PlanScope.regional
                          ? region
                          : null,
                      isGlobal: widget.packageScope == PlanScope.global,
                      title: title,
                      l10n: l10n,
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: EsimSupportNotice(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                    ),
                  ),
                  if (loading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (plans.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                        child: Text(
                          l10n.noPackages,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DataAmountGrid(
                              amounts: dataAmounts,
                              selectedGb: selectedData ?? 0,
                              onSelect: (gb) {
                                final nextDays = [
                                  for (final plan in plans)
                                    if (_sameData(plan.dataGb, gb))
                                      plan.validityDays,
                                ]..sort();
                                setState(() {
                                  _selectedGb = gb;
                                  if (_selectedDays == null ||
                                      !nextDays.contains(_selectedDays)) {
                                    _selectedDays = nextDays.firstOrNull;
                                  }
                                });
                              },
                            ),
                            if (allDays.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              _DurationChips(
                                days: allDays,
                                enabledDays: daysForSelected,
                                selectedDays: selectedDays ?? allDays.first,
                                onSelect: (days) {
                                  if (!daysForSelected.contains(days)) return;
                                  setState(() => _selectedDays = days);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (selected != null)
              Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  10 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xF01A2433)
                      : Colors.white.withValues(alpha: 0.97),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.money(selected.price),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                          color: isDark ? Colors.white : AppColors.lightText,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 148,
                      height: 48,
                      child: FilledButton(
                        onPressed: () {
                          ref.read(checkoutSelectionProvider.notifier).state =
                              CheckoutSelection(
                            country: country,
                            plan: selected,
                          );
                          showCheckoutSheet(context);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.popular,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        child: Text(l10n.buy),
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

class _DataAmountGrid extends StatelessWidget {
  const _DataAmountGrid({
    required this.amounts,
    required this.selectedGb,
    required this.onSelect,
  });

  final List<double> amounts;
  final double selectedGb;
  final ValueChanged<double> onSelect;

  bool _same(double a, double b) => (a - b).abs() < 0.0005;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final half = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final gb in amounts)
              SizedBox(
                width: half,
                child: _DataTile(
                  label: Formatters.dataAmount(gb),
                  selected: _same(gb, selectedGb),
                  onTap: () => onSelect(gb),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DataTile extends StatelessWidget {
  const _DataTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF3BA9E8), Color(0xFF2E8DE8)],
                  )
                : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: selected ? 0.12 : 0.04),
                blurRadius: selected ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 18,
                color: selected ? Colors.white : const Color(0xFF9AA6B8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: selected ? Colors.white : AppColors.lightText,
                  ),
                ),
              ),
              Icon(
                Icons.signal_cellular_alt_rounded,
                size: 18,
                color: selected ? Colors.white : AppColors.popular,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DurationChips extends StatelessWidget {
  const _DurationChips({
    required this.days,
    required this.enabledDays,
    required this.selectedDays,
    required this.onSelect,
  });

  final List<int> days;
  final Set<int> enabledDays;
  final int selectedDays;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final day = days[i];
          final enabled = enabledDays.contains(day);
          final selected = enabled && day == selectedDays;
          return GestureDetector(
            onTap: enabled ? () => onSelect(day) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.popular
                    : Colors.white.withValues(alpha: enabled ? 1 : 0.55),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? AppColors.popular
                      : AppColors.primary.withValues(
                          alpha: enabled ? 0.18 : 0.08,
                        ),
                ),
              ),
              child: Text(
                AppLocalizations.of(context).days(day),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: selected
                      ? Colors.white
                      : AppColors.lightText.withValues(alpha: enabled ? 1 : 0.35),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.country,
    required this.region,
    required this.isGlobal,
    required this.title,
    required this.l10n,
  });

  final Country country;

  /// Set for regional plans: shows the region artwork instead of a photo.
  final RegionDestination? region;

  /// Set for global plans: shows the globe instead of a photo.
  final bool isGlobal;
  final String title;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final region = this.region;
    final onArtwork = region != null || isGlobal;
    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (region != null)
            RegionArtwork(region: region)
          else if (isGlobal) ...[
            const ColoredBox(color: Color(0xFFFFEFC8)),
            const GlobalArtwork(),
            // Keeps the dark labels readable on the dark side of the globe.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00FFEFC8), Color(0xE6FFEFC8)],
                  stops: [0.5, 0.82],
                ),
              ),
            ),
          ] else ...[
            CountryCoverImage(
              countryId: country.id,
              imageUrl: country.imageUrl,
              borderRadius: BorderRadius.zero,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x99000000),
                    Color(0xE6000000),
                  ],
                  stops: [0, 0.38, 0.72, 1],
                ),
              ),
            ),
          ],
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      _CircleIcon(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.lightText,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Balances the back button so the title stays centered.
                      const SizedBox(width: 40),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
              decoration: onArtwork
                  ? null
                  : const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00000000),
                          Color(0xCC000000),
                        ],
                      ),
                    ),
              child: Row(
                children: [
                  _Meta(
                    label: l10n.topUp,
                    value: l10n.available,
                    dark: onArtwork,
                  ),
                  _Meta(
                    label: l10n.networkType,
                    value: l10n.upTo5g,
                    dark: onArtwork,
                  ),
                  _Meta(
                    label: l10n.planType,
                    value: l10n.dataOnly,
                    dark: onArtwork,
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

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: AppColors.lightText),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.label,
    required this.value,
    required this.dark,
  });

  final String label;
  final String value;

  /// Dark text, for the pale region artwork.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark ? AppColors.lightText : Colors.white;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              shadows: dark
                  ? null
                  : const [Shadow(color: Colors.black54, blurRadius: 8)],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              shadows: dark
                  ? null
                  : const [Shadow(color: Colors.black87, blurRadius: 10)],
            ),
          ),
        ],
      ),
    );
  }
}

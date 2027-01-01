import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_flag_tile.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/country_catalog.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/country.dart';
import '../checkout/checkout_screen.dart';

class PackageDetailScreen extends ConsumerWidget {
  const PackageDetailScreen({
    super.key,
    required this.countryId,
    required this.packageCode,
  });

  final String countryId;
  final String packageCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final countries = ref.watch(countriesProvider);
    final country = countries.where((c) => c.id == countryId).firstOrNull ??
        (countries.isEmpty ? null : countries.first);
    final plansAsync = ref.watch(packagesProvider(countryId));
    final plan = plansAsync.valueOrNull
        ?.where((p) => p.id == packageCode)
        .firstOrNull;

    if (plansAsync.isLoading && plan == null) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (plan == null || country == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(),
        body: Center(child: Text(l10n.packageNotFound)),
      );
    }

    final codes = plan.locationCodes.isNotEmpty
        ? plan.locationCodes
        : [country.id];
    final covered = [
      for (final code in codes)
        countries.where((c) => c.id == code).firstOrNull ??
            Country(
              id: code,
              name: catalogCountryNames[code] ?? code.toUpperCase(),
              flag: '',
              region: '',
              startingPrice: 0,
              networksAvailable: 0,
              imageUrl: '',
            ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(country: country, plan: plan),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: GlassPanel(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(18),
                      intensity: GlassIntensity.medium,
                      child: Column(
                        children: [
                          _InfoRow(label: l10n.package, value: l10n.planName(plan.name)),
                          _InfoRow(label: l10n.packageCode, value: plan.id),
                          _InfoRow(
                            label: l10n.dataOnly,
                            value: Formatters.dataAmount(plan.dataGb),
                          ),
                          _InfoRow(
                            label: l10n.validity,
                            value: l10n.days(plan.validityDays),
                          ),
                          _InfoRow(
                            label: l10n.price,
                            value: Formatters.money(plan.price),
                          ),
                          _InfoRow(label: l10n.currency, value: plan.currency),
                          if (plan.discountPercentage > 0)
                            _InfoRow(
                              label: l10n.discount,
                              value:
                                  '${plan.discountPercentage.toStringAsFixed(0)}%  (-${Formatters.money(plan.discountAmount)})',
                            ),
                          _InfoRow(
                            label: l10n.countries,
                            value: '${covered.length}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Text(
                      l10n.availableInCountries(covered.length),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.7,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final item = covered[i];
                        return CountryFlagTile(
                          countryId: item.id,
                          name: item.displayName(l10n.countryName(item.id)),
                          startingPrice: item.startingPrice,
                          imageUrl: item.imageUrl,
                          compact: true,
                          onTap: () =>
                              context.push('/home/country/${item.id}'),
                        );
                      },
                      childCount: covered.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xF01A2433)
                  : Colors.white.withValues(alpha: 0.96),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: PrimaryButton(
                label: '${l10n.placeOrderNow}  ${Formatters.money(plan.price)}',
                variant: ButtonVariant.yellow,
                onPressed: () {
                  ref.read(checkoutSelectionProvider.notifier).state =
                      CheckoutSelection(country: country, plan: plan);
                  showCheckoutSheet(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.country, required this.plan});

  final Country country;
  final DataPlan plan;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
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
                  Color(0xE6000000),
                ],
                stops: [0, 0.4, 1],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CircleIcon(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      CountryFlagImage(
                        countryId: country.id,
                        size: 28,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    AppLocalizations.of(context).planName(plan.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${Formatters.dataAmount(plan.dataGb)}  ·  ${AppLocalizations.of(context).days(plan.validityDays)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    Formatters.money(plan.price),
                    style: AppTheme.priceStyle(
                      context,
                      fontSize: 28,
                      color: Colors.white,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/pill_tag.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/shimmer_box.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owned_esim.dart';

class MyEsimsScreen extends ConsumerStatefulWidget {
  const MyEsimsScreen({super.key});

  @override
  ConsumerState<MyEsimsScreen> createState() => _MyEsimsScreenState();
}

class _MyEsimsScreenState extends ConsumerState<MyEsimsScreen> {
  int _tab = 0;

  Future<void> _refresh() async {
    ref.read(esimsLoadingProvider.notifier).state = true;
    try {
      await ref.read(ordersControllerProvider.notifier).refresh();
    } finally {
      ref.read(esimsLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final esims = ref.watch(ownedEsimsProvider);
    final loading = ref.watch(esimsLoadingProvider);
    final active = esims.where((e) => !e.isCompleted).toList();
    final completed = esims.where((e) => e.isCompleted).toList();
    final visible = _tab == 0 ? active : completed;
    final emptyTitle = _tab == 0 ? l10n.noActiveEsims : l10n.noCompletedEsims;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: Text(l10n.myEsims),
        actions: [
          IconButton(
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.add),
            tooltip: l10n.buyPlan,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  _EsimTab(
                    label: l10n.activeTab,
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _EsimTab(
                    label: l10n.completedTab,
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              onRefresh: _refresh,
              child: loading
                  ? ListView(
                      children: const [
                        EsimCardSkeleton(),
                        EsimCardSkeleton(),
                        EsimCardSkeleton(),
                      ],
                    )
                  : visible.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Icon(
                              Icons.sim_card_outlined,
                              size: 72,
                              color: Theme.of(context).hintColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              emptyTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.browsePlansHint,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).hintColor,
                                  ),
                            ),
                            const SizedBox(height: 24),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 40),
                              child: PrimaryButton(
                                label: l10n.browsePlans,
                                onPressed: () => context.go('/home'),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                          itemCount: visible.length,
                          itemBuilder: (context, i) {
                            final e = visible[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _EsimCard(
                                esim: e,
                                onTap: () => context.push('/esims/${e.id}'),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EsimTab extends StatelessWidget {
  const _EsimTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.popular : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: selected ? Colors.white : AppColors.lightText,
            ),
          ),
        ),
      ),
    );
  }
}

class _EsimCard extends StatelessWidget {
  const _EsimCard({required this.esim, required this.onTap});

  final OwnedEsim esim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Hero(
      tag: 'esim-${esim.id}',
      child: Material(
        color: Colors.transparent,
        child: GlassPanel(
          borderRadius: 22,
          padding: const EdgeInsets.all(16),
          intensity: GlassIntensity.medium,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CountryFlagImage(
                    countryId: esim.countryId,
                    size: 36,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.placeName(esim.countryName),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          l10n.planName(esim.planName),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  PillTag.status(
                    esim.status,
                    label: l10n.esimStatus(esim.status),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: esim.usageRatio,
                  minHeight: 8,
                  backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation(
                    esim.usageRatio > 0.85
                        ? AppColors.warning
                        : AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.dataUsedOf(
                        Formatters.dataAmount(esim.dataUsedGb),
                        Formatters.dataAmount(esim.dataTotalGb),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    esim.daysRemaining > 0
                        ? l10n.daysLeftShort(esim.daysRemaining)
                        : l10n.statusExpired,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_svg_icon.dart';
import '../../core/widgets/country_image.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/region_cards.dart';
import '../../core/widgets/share_earn_fab.dart';
import '../../core/widgets/shimmer_box.dart';
import '../../data/providers.dart';
import '../../data/region_catalog.dart';
import '../../l10n/app_localizations.dart';
import '../../models/country.dart';
import '../../models/user_profile.dart';
import '../profile/notifications_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _promoController = PageController(viewportFraction: 0.94);
  int _promoIndex = 0;
  Timer? _promoTimer;

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_promoController.hasClients) return;
      final banners = ref.read(promoBannersProvider);
      if (banners.isEmpty) return;
      _promoIndex = (_promoIndex + 1) % banners.length;
      _promoController.animateToPage(
        _promoIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _refresh() => refreshHomeData(ref);

  Future<void> _openBanner(PromoBanner banner) async {
    final raw = banner.linkUrl.trim();
    if (raw.isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _bannerTitle(AppLocalizations l10n, PromoBanner b) {
    return switch (b.titleKey) {
      'promoCashbackTitle' => l10n.promoCashbackTitle,
      'promoInviteTitle' => l10n.promoInviteTitle,
      'promoTrialTitle' => l10n.promoTrialTitle,
      _ => b.titleKey,
    };
  }

  String _bannerSubtitle(AppLocalizations l10n, PromoBanner b) {
    return switch (b.subtitleKey) {
      'promoCashbackSubtitle' => l10n.promoCashbackSubtitle,
      'promoInviteSubtitle' => l10n.promoInviteSubtitle,
      'promoTrialSubtitle' => l10n.promoTrialSubtitle,
      _ => b.subtitleKey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(userProvider);
    final popular = ref.watch(popularCountriesProvider);
    final banners = ref.watch(promoBannersProvider);
    final safePromoIndex =
        banners.isEmpty ? 0 : _promoIndex % banners.length;
    final filtered = ref.watch(filteredHomeCountriesProvider);
    final scope = ref.watch(homeScopeFilterProvider);
    final loading = ref.watch(homeLoadingProvider);

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _TopBar(user: user)),
                if (loading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: ShimmerBox(height: 148, radius: 24),
                    ),
                  )
                else if (banners.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _PromoCarousel(
                      controller: _promoController,
                      banners: banners,
                      index: safePromoIndex,
                      titleOf: (b) => _bannerTitle(l10n, b),
                      subtitleOf: (b) => _bannerSubtitle(l10n, b),
                      onChanged: (i) => setState(() => _promoIndex = i),
                      onOpen: _openBanner,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: GestureDetector(
                      onTap: () => context.push('/home/search'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.1)
                              : const Color(0xCC1A4A6E),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Row(
                          children: [
                            const AppSvgIcon(
                              AppIcons.search,
                              size: 20,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.searchTravel,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      children: [
                        _ScopeChip(
                          label: l10n.local,
                          selected: scope == PlanScope.local,
                          onTap: () =>
                              ref.read(homeScopeFilterProvider.notifier).state =
                                  PlanScope.local,
                        ),
                        const SizedBox(width: 8),
                        _ScopeChip(
                          label: l10n.regional,
                          selected: scope == PlanScope.regional,
                          onTap: () =>
                              ref.read(homeScopeFilterProvider.notifier).state =
                                  PlanScope.regional,
                        ),
                        const SizedBox(width: 8),
                        _ScopeChip(
                          label: l10n.global,
                          selected: scope == PlanScope.global,
                          onTap: () =>
                              ref.read(homeScopeFilterProvider.notifier).state =
                                  PlanScope.global,
                        ),
                      ],
                    ),
                  ),
                ),
                if (loading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          ShimmerBox(height: 160, radius: 22),
                          SizedBox(height: 16),
                          ShimmerBox(height: 100, radius: 20),
                        ],
                      ),
                    ),
                  )
                else ...[
                  if (scope == PlanScope.local) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        child: Text(
                          l10n.popularEsim,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 210,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 88, 0),
                          scrollDirection: Axis.horizontal,
                          itemCount: popular.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 14),
                          itemBuilder: (context, i) {
                            final c = popular[i];
                            return _PopularPhotoCard(
                              country: c,
                              name: c.displayName(l10n.countryName(c.id)),
                              onTap: () =>
                                  context.push('/home/country/${c.id}'),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                  if (scope == PlanScope.regional)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: regionalDestinations.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 1.02,
                          ),
                          itemBuilder: (context, i) {
                            final region = regionalDestinations[i];
                            return RegionMapCard(
                              region: region,
                              onTap: () => context.push(
                                '/home/country/${region.openCountryId}'
                                '?scope=regional&region=${region.id}',
                              ),
                            );
                          },
                        ),
                      ),
                    )
                  else if (scope == PlanScope.global)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                        child: GlobalCoverageCard(
                          onTap: () => context.push(
                            '/home/country/us?scope=global',
                          ),
                        ),
                      ),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Text(
                          l10n.allEsimDestinations,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.7,
                        ),
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final c = filtered[i];
                          return _DestinationGridCard(
                            country: c,
                            name: c.displayName(l10n.countryName(c.id)),
                            onTap: () =>
                                context.push('/home/country/${c.id}'),
                          );
                        }, childCount: filtered.length),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
              ),
              const Positioned.fill(child: DraggableShareEarnFab()),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unread = ref
        .watch(notificationsStateProvider)
        .items
        .where((item) => !item.read)
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          InkWell(onTap: (){
            context.push('/profile/wallet');
          },
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xE61C2430) : Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    Formatters.money(user.cashbackBalance),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // GestureDetector(
                  //   onTap: () => context.push('/profile/wallet'),
                  //   child: Container(
                  //     width: 22,
                  //     height: 22,
                  //     decoration: const BoxDecoration(
                  //       color: AppColors.primary,
                  //       shape: BoxShape.circle,
                  //     ),
                  //     child: const Icon(Icons.add, size: 16, color: Colors.white),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: unread > 0 ? 'Notifications, $unread unread' : 'Notifications',
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                      shape: CircleBorder(
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showAppNotificationsSheet(context, ref);
                        },
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Center(
                            child: AppSvgIcon(
                              AppIcons.notification,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      top: -4,
                      child: IgnorePointer(
                        child: AnimatedScale(
                          scale: unread > 0 ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF4D4F),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                height: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )        ],
      ),
    );
  }
}

class _PromoCarousel extends StatelessWidget {
  const _PromoCarousel({
    required this.controller,
    required this.banners,
    required this.index,
    required this.titleOf,
    required this.subtitleOf,
    required this.onChanged,
    required this.onOpen,
  });

  final PageController controller;
  final List<PromoBanner> banners;
  final int index;
  final String Function(PromoBanner) titleOf;
  final String Function(PromoBanner) subtitleOf;
  final ValueChanged<int> onChanged;
  final ValueChanged<PromoBanner> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 156,
          child: PageView.builder(
            controller: controller,
            itemCount: banners.length,
            onPageChanged: onChanged,
            itemBuilder: (context, i) {
              final b = banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () => onOpen(b),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: b.hasImage
                            ? null
                            : (i == 0
                                ? AppColors.promoGradient
                                : LinearGradient(
                                    colors: [Color(b.colorA), Color(b.colorB)],
                                  )),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFC107).withValues(alpha: 0.22),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (b.hasImage)
                            Image.network(
                              b.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const ColoredBox(
                                color: Color(0xFF1E8AD4),
                              ),
                            ),
                          if (b.hasImage)
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x00000000),
                                    Color(0x99000000),
                                  ],
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        titleOf(b),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: b.hasImage
                                              ? Colors.white
                                              : AppColors.lightText,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 20,
                                          height: 1.2,
                                        ),
                                      ),
                                      if (subtitleOf(b).isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          subtitleOf(b),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: (b.hasImage
                                                    ? Colors.white
                                                    : AppColors.lightText)
                                                .withValues(alpha: 0.78),
                                            fontSize: 13,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (!b.hasImage) const _PromoCharacter(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (i) {
            final active = i == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? Colors.white.withValues(alpha: 0.16) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected
                  ? (isDark ? Colors.white : AppColors.lightText)
                  : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoCharacter extends StatelessWidget {
  const _PromoCharacter();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 110,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 64,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Positioned(
            top: 8,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFFFCC80),
              child: Text('😊', style: TextStyle(fontSize: 26)),
            ),
          ),
          const Positioned(
            right: 4,
            top: 36,
            child: Text('👋', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
  }
}

class _PopularPhotoCard extends StatelessWidget {
  const _PopularPhotoCard({
    required this.country,
    required this.name,
    required this.onTap,
  });

  final Country country;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 158,
          height: 210,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CountryCoverImage(
                countryId: country.id,
                imageUrl: country.imageUrl,
                borderRadius: BorderRadius.zero,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: CountryFlagImage(
                  countryId: country.id,
                  size: 28,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationGridCard extends StatelessWidget {
  const _DestinationGridCard({
    required this.country,
    required this.name,
    required this.onTap,
  });

  final Country country;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColors.cardFill(isDark),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.white,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow(isDark),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              CountryFlagImage(
                countryId: country.id,
                size: 34,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: isDark ? Colors.white : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

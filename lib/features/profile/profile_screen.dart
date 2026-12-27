import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/referral_share.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import 'notifications_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(localeProvider);
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final maxHeight = MediaQuery.sizeOf(ctx).height * 0.7;
        return SafeArea(
          child: GlassPanel(
            borderRadius: 24,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            intensity: GlassIntensity.strong,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chooseLanguage,
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    for (final lang in AppLanguage.values)
                      ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.accent.withValues(alpha: 0.12),
                          child: Text(
                            lang.code.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(
                          lang.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: lang == current
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.accent,
                              )
                            : null,
                        onTap: () => Navigator.pop(ctx, lang),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (selected != null) {
      ref.read(localeProvider.notifier).state = selected;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(userProvider);
    final language = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.profile,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ProfileCard(
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/profile/wallet'),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF7C5CFF)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.stars_rounded,
                              color: Color(0xFF7C5CFF),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.bonusBalance,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                                Text(
                                  Formatters.money(user.cashbackBalance),
                                  style: AppTheme.priceStyle(
                                    context,
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.referralExplain,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.popular.withValues(alpha: 0.28),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.referralCode,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                                Text(
                                  user.referralCode,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                shareReferralCode(context, user.referralCode),
                            icon: Icon(
                              Icons.ios_share_rounded,
                              size: 18,
                              color: AppColors.popular,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton(
                        onPressed: () =>
                            shareReferralCode(context, user.referralCode),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.popular,
                          side: const BorderSide(color: AppColors.popular),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        child: Text(l10n.shareCode),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                isDark: isDark,
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor:
                              AppColors.popular.withValues(alpha: 0.14),
                          child: Text(
                            user.avatarInitials,
                            style: const TextStyle(
                              color: AppColors.popular,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (user.email.isNotEmpty)
                      _ProfileRow(
                        icon: Icons.verified_rounded,
                        iconColor: AppColors.success,
                        title: l10n.emailVerified,
                        tappable: false,
                      ),
                    _ProfileRow(
                      icon: Icons.person_outline_rounded,
                      title: l10n.account,
                      onTap: () => context.push('/profile/account'),
                    ),
                    _ProfileRow(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.orderHistory,
                      onTap: () => context.go('/esims'),
                    ),
                    _ProfileRow(
                      icon: Icons.credit_card_outlined,
                      title: l10n.savedCards,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.savedCards)),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                isDark: isDark,
                child: Column(
                  children: [
                    _ProfileRow(
                      icon: Icons.translate_rounded,
                      title: l10n.language,
                      trailing: language.label,
                      onTap: () => _pickLanguage(context, ref),
                    ),
                    _ProfileRow(
                      icon: Icons.notifications_none_rounded,
                      title: l10n.notificationSettings,
                      onTap: () => showAppNotificationsSheet(context, ref),
                    ),
                    _ProfileRow(
                      icon: Icons.help_outline_rounded,
                      title: l10n.helpCenter,
                      onTap: () => context.push('/profile/support'),
                    ),
                    _ProfileRow(
                      icon: Icons.quiz_outlined,
                      title: l10n.faq,
                      onTap: () => context.push('/profile/support'),
                    ),
                    _ProfileRow(
                      icon: Icons.info_outline_rounded,
                      title: l10n.additionalInfo,
                      onTap: () {},
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      secondary: Icon(
                        Icons.dark_mode_outlined,
                        size: 20,
                        color: AppColors.popular,
                      ),
                      title: Text(
                        l10n.darkMode,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      value: isDark,
                      activeThumbColor: AppColors.accent,
                      onChanged: (v) {
                        ref.read(themeModeProvider.notifier).state =
                            v ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                isDark: isDark,
                child: _ProfileRow(
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.error,
                  title: l10n.logOut,
                  titleColor: AppColors.error,
                  showChevron: false,
                  onTap: () {
                    ref.read(authStateProvider.notifier).logout();
                    context.go('/auth');
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ver. 1.0.0',
                style: TextStyle(
                  color: Theme.of(context).hintColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.child,
    required this.isDark,
  });

  final Widget child;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF21A2433) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.iconColor,
    this.titleColor,
    this.showChevron = true,
    this.tappable = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final String? trailing;
  final Color? iconColor;
  final Color? titleColor;
  final bool showChevron;
  final bool tappable;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: tappable ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.popular).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: iconColor ?? AppColors.popular,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  color: titleColor,
                ),
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  trailing!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).hintColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (showChevron && tappable)
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Theme.of(context).hintColor,
              ),
          ],
        ),
      ),
    );
  }
}

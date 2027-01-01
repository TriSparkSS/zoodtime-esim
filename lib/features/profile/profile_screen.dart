import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_links.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass.dart';
import '../../data/esim_support.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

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
      await ref.read(sessionStoreProvider).saveLanguage(selected.code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(userProvider);
    final esimSupport = ref.watch(esimSupportProvider).valueOrNull;
    final language = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return SoftSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.profile), centerTitle: true),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _AccountCard(
                initials: user.avatarInitials,
                needsEmail: user.email.isEmpty,
                onTap: () => context.push('/profile/account'),
              ),
              const SizedBox(height: 24),
              _Group(
                isDark: isDark,
                children: [
                  _ProfileRow(
                    icon: esimSupport == false
                        ? Icons.warning_amber_rounded
                        : Icons.phone_iphone_rounded,
                    colors: esimSupport == false ? _amber : _green,
                    title: switch (esimSupport) {
                      true => l10n.deviceSupportsEsim,
                      false => l10n.deviceMayNotSupportEsimShort,
                      null => l10n.checkEsimSupport,
                    },
                    trailing: l10n.supportedDevices,
                    onTap: () => context.push('/profile/devices'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _Group(
                isDark: isDark,
                children: [
                  _ProfileRow(
                    icon: Icons.translate_rounded,
                    colors: _blue,
                    title: l10n.language,
                    trailing: language.label,
                    trailingPill: true,
                    onTap: () => _pickLanguage(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Group(
                isDark: isDark,
                children: [
                  _ProfileRow(
                    icon: Icons.receipt_long_outlined,
                    colors: _blue,
                    title: l10n.orderHistory,
                    onTap: () => context.go('/esims'),
                  ),
                  _ProfileRow(
                    icon: Icons.dark_mode_outlined,
                    colors: _slate,
                    title: l10n.darkMode,
                    control: Switch.adaptive(
                      value: isDark,
                      activeThumbColor: AppColors.accent,
                      onChanged: (v) {
                        ref.read(themeModeProvider.notifier).state =
                            v ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Group(
                isDark: isDark,
                children: [
                  _ProfileRow(
                    icon: Icons.play_circle_outline_rounded,
                    colors: _gold,
                    title: l10n.instructions,
                    onTap: () => context.push('/profile/instructions'),
                  ),
                  _ProfileRow(
                    icon: Icons.headset_mic_outlined,
                    colors: _gold,
                    title: l10n.helpAndContact,
                    onTap: () => context.push('/profile/support'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Group(
                isDark: isDark,
                children: [
                  _ProfileRow(
                    icon: Icons.info_outline_rounded,
                    colors: _slate,
                    title: l10n.privacyPolicy,
                    onTap: () => openAppLink(AppLinks.privacy(language.apiCode)),
                  ),
                  _ProfileRow(
                    icon: Icons.info_outline_rounded,
                    colors: _slate,
                    title: l10n.termsAndConditions,
                    onTap: () => openAppLink(AppLinks.terms(language.apiCode)),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.read(authStateProvider.notifier).logout();
                    context.go('/auth');
                  },
                  child: Text(
                    l10n.logOut,
                    style: const TextStyle(
                      color: AppColors.popular,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.popular,
                    ),
                  ),
                ),
              ),
              Text(
                l10n.appVersion('1.0.0'),
                textAlign: TextAlign.center,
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

const _green = [Color(0xFF22D35E), Color(0xFF0FA83F)];
const _amber = [Color(0xFFFBBF24), Color(0xFFD97706)];
const _blue = [Color(0xFF4FB2FF), Color(0xFF2486F0)];
const _gold = [Color(0xFFE0CC33), Color(0xFFBCA200)];
const _slate = [Color(0xFF7D97B2), Color(0xFF596470)];

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.initials,
    required this.needsEmail,
    required this.onTap,
  });

  final String initials;
  final bool needsEmail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5BB8FF), Color(0xFF1F7AF0)],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              const PositionedDirectional(
                end: 130,
                top: 6,
                child: Icon(Icons.cloud, color: Color(0x4DFFFFFF), size: 30),
              ),
              const PositionedDirectional(
                end: 48,
                bottom: 10,
                child: Icon(Icons.cloud, color: Color(0x59FFFFFF), size: 46),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B3A5C),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        if (needsEmail)
                          const PositionedDirectional(
                            end: -2,
                            top: -2,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: AppColors.error,
                              child: Icon(
                                Icons.priority_high_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.accountSettings,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          if (needsEmail) ...[
                            const SizedBox(height: 3),
                            Text(
                              l10n.addEmail,
                              style: const TextStyle(
                                color: AppColors.accentSoft,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White card holding one or more rows, with a line between them.
class _Group extends StatelessWidget {
  const _Group({required this.children, required this.isDark});

  final List<Widget> children;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final line = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFE6ECF2);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow(isDark),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.cardFill(isDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: line),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.colors,
    required this.title,
    this.onTap,
    this.trailing,
    this.trailingPill = false,
    this.control,
  });

  final IconData icon;
  final List<Color> colors;
  final String title;
  final VoidCallback? onTap;
  final String? trailing;
  final bool trailingPill;

  /// Replaces the arrow, for example with a switch.
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 24, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
            ),
            if (trailing != null)
              Container(
                constraints: BoxConstraints(maxWidth: trailingPill ? 140 : 110),
                margin: const EdgeInsetsDirectional.only(start: 8),
                padding: trailingPill
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
                    : EdgeInsets.zero,
                decoration: trailingPill
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0x33808B99)),
                      )
                    : null,
                child: Text(
                  trailing,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            control ?? const Icon(Icons.chevron_right_rounded, size: 24),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/esim_support.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Green badge when the phone supports eSIM, warning when it may not.
/// Informational only: it never blocks a purchase.
class EsimSupportNotice extends ConsumerWidget {
  const EsimSupportNotice({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supported = ref.watch(esimSupportProvider).valueOrNull;
    if (supported == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = supported ? AppColors.success : AppColors.warning;

    return Padding(
      padding: padding,
      child: Material(
        color: isDark ? const Color(0xFF1A2433) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/profile/devices'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  supported
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supported
                            ? l10n.deviceSupportsEsim
                            : l10n.deviceMayNotSupportEsim,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          height: 1.35,
                        ),
                      ),
                      if (!supported) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.listOfEsimPhones,
                          style: const TextStyle(
                            color: AppColors.popular,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.popular,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

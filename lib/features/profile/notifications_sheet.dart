import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';

Future<void> showAppNotificationsSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  await ref.read(notificationsStateProvider.notifier).refresh(markRead: true);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      return Consumer(
        builder: (ctx, sheetRef, _) {
          final state = sheetRef.watch(notificationsStateProvider);
          return GlassPanel(
            borderRadius: 24,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            intensity: GlassIntensity.strong,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.55,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notifications,
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: state.loading
                          ? const Center(child: CircularProgressIndicator())
                          : state.items.isEmpty
                              ? Center(child: Text(l10n.noNotifications))
                              : ListView.separated(
                                  itemCount: state.items.length,
                                  separatorBuilder: (_, _) =>
                                      const Divider(height: 20),
                                  itemBuilder: (_, i) {
                                    return _NotificationTile(
                                      item: state.items[i],
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        child: const Icon(Icons.notifications_none, color: AppColors.primary),
      ),
      title: Text(
        item.title.isEmpty ? l10n.notifications : item.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        item.body.isEmpty ? l10n.dateTime(item.createdAt) : item.body,
      ),
    );
  }
}

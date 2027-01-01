import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/phone_models.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = ref.watch(voipNumberProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.phone),
        actions: [
          if (number != null)
            IconButton(
              onPressed: () => context.push('/phone/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
      floatingActionButton: number == null
          ? null
          : FloatingActionButton(
              onPressed: () => context.push('/phone/dial'),
              backgroundColor: AppColors.accent,
              child: const Icon(Icons.dialpad, color: Colors.white),
            ),
      body: number == null
          ? _NoNumberPromo(onGet: () => context.push('/phone/numbers'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: _NumberHeader(number: number),
                ),
                TabBar(
                  controller: _tabs,
                  labelColor: AppColors.accent,
                  unselectedLabelColor: Theme.of(context).hintColor,
                  indicatorColor: AppColors.accent,
                  tabs: [
                    Tab(text: l10n.phoneCalls),
                    Tab(text: l10n.phoneMessages),
                    Tab(text: l10n.phoneContacts),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: const [
                      _CallsTab(),
                      _MessagesTab(),
                      _ContactsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _NoNumberPromo extends StatelessWidget {
  const _NoNumberPromo({required this.onGet});

  final VoidCallback onGet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                const Icon(Icons.phone_iphone, color: Colors.white, size: 56),
                const SizedBox(height: 16),
                Text(
                  l10n.getYourNumber,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.secondNumberHint(l10n.perMonth(Formatters.money(2.99))),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: l10n.chooseNumber,
                  onPressed: onGet,
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _NumberHeader extends StatelessWidget {
  const _NumberHeader({required this.number});

  final VoipNumber number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.walletGradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(number.flag, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: number.number));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.numberCopied),
                      ),
                    );
                  },
                  child: Text(
                    Formatters.phonePretty(number.number),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const Icon(Icons.copy, color: Colors.white70, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                l10n.callCredit(Formatters.money(number.callCredit)),
                style: AppTheme.priceStyle(
                  context,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              ),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.demoAction(l10n.addFunds))),
                  );
                },
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text(l10n.addFunds),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallsTab extends ConsumerWidget {
  const _CallsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callLogProvider);
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: calls.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, i) {
        final c = calls[i];
        final icon = switch (c.direction) {
          CallDirection.inbound => Icons.call_received,
          CallDirection.outbound => Icons.call_made,
          CallDirection.missed => Icons.call_missed,
        };
        final color = c.direction == CallDirection.missed
            ? AppColors.error
            : AppColors.success;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(
            c.contactName,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: c.direction == CallDirection.missed
                  ? AppColors.error
                  : null,
            ),
          ),
          subtitle: Text(c.number),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppLocalizations.of(context).time(c.timestamp),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (c.duration > Duration.zero)
                Text(
                  AppLocalizations.of(context).callDuration(c.duration),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MessagesTab extends ConsumerWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threads = ref.watch(smsThreadsProvider);
    return ListView.separated(
      itemCount: threads.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, i) {
        final t = threads[i];
        return ListTile(
          onTap: () => context.push('/phone/sms/${t.id}'),
          leading: CircleAvatar(
            backgroundColor: AppColors.accent.withValues(alpha: 0.15),
            child: Text(
              t.contactName.characters.first,
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          title: Text(
            t.contactName,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            t.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppLocalizations.of(context).time(t.timestamp),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (t.unread > 0) ...[
                const SizedBox(height: 4),
                CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    '${t.unread}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ContactsTab extends ConsumerStatefulWidget {
  const _ContactsTab();

  @override
  ConsumerState<_ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends ConsumerState<_ContactsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(contactsProvider).where((c) {
      return c.name.toLowerCase().contains(_query.toLowerCase()) ||
          c.number.contains(_query);
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).searchContacts,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, i) {
              final c = contacts[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    c.name.characters.first,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  c.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(c.number),
                trailing: IconButton(
                  icon: const Icon(Icons.phone_outlined),
                  onPressed: () => context.push('/phone/dial'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

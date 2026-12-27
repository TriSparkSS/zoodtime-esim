import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/providers.dart';

class CallSettingsScreen extends ConsumerStatefulWidget {
  const CallSettingsScreen({super.key});

  @override
  ConsumerState<CallSettingsScreen> createState() => _CallSettingsScreenState();
}

class _CallSettingsScreenState extends ConsumerState<CallSettingsScreen> {
  late final TextEditingController _forwardController;

  @override
  void initState() {
    super.initState();
    _forwardController = TextEditingController(
      text: ref.read(callForwardingNumberProvider),
    );
  }

  @override
  void dispose() {
    _forwardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final forwarding = ref.watch(callForwardingEnabledProvider);
    final privateId = ref.watch(showPrivateCallerIdProvider);
    final number = ref.watch(voipNumberProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Call settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Call Forwarding',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Forward incoming calls'),
            subtitle: const Text('Route calls to another number'),
            value: forwarding,
            activeThumbColor: AppColors.accent,
            onChanged: (v) =>
                ref.read(callForwardingEnabledProvider.notifier).state = v,
          ),
          if (forwarding)
            TextField(
              controller: _forwardController,
              decoration: const InputDecoration(
                labelText: 'Destination number',
                hintText: '+1 415 555 0100',
              ),
              keyboardType: TextInputType.phone,
              onChanged: (v) =>
                  ref.read(callForwardingNumberProvider.notifier).state = v,
            ),
          const SizedBox(height: 28),
          Text(
            'Caller ID',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              number == null
                  ? 'Show my eSIMo number'
                  : 'Show ${number.number}',
            ),
            leading: Icon(
              privateId ? Icons.radio_button_off : Icons.radio_button_checked,
              color: AppColors.accent,
            ),
            onTap: () =>
                ref.read(showPrivateCallerIdProvider.notifier).state = false,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show as private'),
            leading: Icon(
              privateId ? Icons.radio_button_checked : Icons.radio_button_off,
              color: AppColors.accent,
            ),
            onTap: () =>
                ref.read(showPrivateCallerIdProvider.notifier).state = true,
          ),
        ],
      ),
    );
  }
}

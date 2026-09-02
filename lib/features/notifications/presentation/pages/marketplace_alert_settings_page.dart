import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_providers.dart';

class MarketplaceAlertSettingsPage extends ConsumerWidget {
  const MarketplaceAlertSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferenceStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Store & Marketplace Alert Settings')),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Enable Order & Delivery Alerts'),
                subtitle: const Text(
                    'Order confirmation, shipped, and out-for-delivery updates'),
                value: prefs.marketplaceAlerts,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo.updatePreferences(
                      prefs.copyWith(marketplaceAlerts: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

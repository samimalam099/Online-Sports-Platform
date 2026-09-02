import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/notification_providers.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferenceStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Master Controls',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SwitchListTile(
                title: const Text('Push Notifications'),
                subtitle: const Text('Receive push alerts on device'),
                value: prefs.pushEnabled,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(pushEnabled: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
              ),
              SwitchListTile(
                title: const Text('In-App Notification Center'),
                subtitle:
                    const Text('Receive notifications in notification tab'),
                value: prefs.inAppEnabled,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(inAppEnabled: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
              ),
              const Divider(height: 32),
              const Text(
                'Alert Categories',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ListTile(
                title: const Text('Live Match Alerts'),
                subtitle: const Text('Scores, start times, results'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/match'),
              ),
              ListTile(
                title: const Text('Tournament Alerts'),
                subtitle: const Text('Fixtures, registrations, results'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/tournament'),
              ),
              ListTile(
                title: const Text('Academy & Membership Alerts'),
                subtitle: const Text('Batch times, expiry reminders'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/academy'),
              ),
              ListTile(
                title: const Text('Booking & Session Alerts'),
                subtitle: const Text('Venue confirmations, 1h/24h reminders'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/booking'),
              ),
              ListTile(
                title: const Text('Store & Order Alerts'),
                subtitle:
                    const Text('Order confirmed, shipped, out for delivery'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/marketplace'),
              ),
              const Divider(height: 32),
              const Card(
                color: Colors.amber,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.shield, color: Colors.black87),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Critical Security & Account alerts cannot be disabled.',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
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

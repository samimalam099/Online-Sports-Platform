import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/notification_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferenceStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Notification Settings'))),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                context.tr('Master Controls'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SwitchListTile(
                title: Text(context.tr('Push Notifications')),
                subtitle: Text(context.tr('Receive push alerts on device')),
                value: prefs.pushEnabled,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(pushEnabled: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
              ),
              SwitchListTile(
                title: Text(context.tr('In-App Notification Center')),
                subtitle:
                    Text(context.tr('Receive notifications in notification tab')),
                value: prefs.inAppEnabled,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(inAppEnabled: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
              ),
              const Divider(height: 32),
              Text(
                context.tr('Alert Categories'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ListTile(
                title: Text(context.tr('Live Match Alerts')),
                subtitle: Text(context.tr('Scores, start times, results')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/match'),
              ),
              ListTile(
                title: Text(context.tr('Tournament Alerts')),
                subtitle: Text(context.tr('Fixtures, registrations, results')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/tournament'),
              ),
              ListTile(
                title: Text(context.tr('Academy & Membership Alerts')),
                subtitle: Text(context.tr('Batch times, expiry reminders')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/academy'),
              ),
              ListTile(
                title: Text(context.tr('Booking & Session Alerts')),
                subtitle: Text(context.tr('Venue confirmations, 1h/24h reminders')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/booking'),
              ),
              ListTile(
                title: Text(context.tr('Store & Order Alerts')),
                subtitle:
                    Text(context.tr('Order confirmed, shipped, out for delivery')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notification-settings/marketplace'),
              ),
              const Divider(height: 32),
              Card(
                color: Colors.amber,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.shield, color: Colors.black87),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.tr('Critical Security & Account alerts cannot be disabled.'),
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
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}

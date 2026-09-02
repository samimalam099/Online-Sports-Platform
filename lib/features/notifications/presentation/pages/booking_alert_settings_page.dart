import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_providers.dart';

class BookingAlertSettingsPage extends ConsumerWidget {
  const BookingAlertSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferenceStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking & Session Alert Settings')),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Enable Venue Booking Alerts'),
                subtitle: const Text('Confirmations, 24h & 1h court reminders'),
                value: prefs.bookingAlerts,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(bookingAlerts: val));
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

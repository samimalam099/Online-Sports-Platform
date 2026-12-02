import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentAlertSettingsPage extends ConsumerWidget {
  const TournamentAlertSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferenceStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Tournament Alert Settings'))),
      body: prefsAsync.when(
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: Text(context.tr('Enable Tournament Alerts')),
                subtitle: Text(
                    context.tr('Fixtures, standings, and registration confirmations')),
                value: prefs.tournamentAlerts,
                onChanged: (val) async {
                  final repo = ref.read(notificationRepositoryProvider);
                  await repo
                      .updatePreferences(prefs.copyWith(tournamentAlerts: val));
                  ref.invalidate(notificationPreferenceStateProvider);
                },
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

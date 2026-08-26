import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/notification_preference.dart';
import '../providers/notification_providers.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: prefsAsync.when(
        data: (prefs) {
          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alert Categories', style: AppTypography.h2),
                AppSpacing.gapXs,
                Text(
                  'Choose which event updates you want to receive via Push and In-App notifications.',
                  style: AppTypography.caption,
                ),
                AppSpacing.gapMd,

                SwitchListTile(
                  title: const Text('Match Updates'),
                  subtitle: const Text(
                      'Live score updates, match starts & fixture changes'),
                  value: prefs.matchesEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(matchesEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('Tournament Announcements'),
                  subtitle:
                      const Text('Registration alerts & fixture schedules'),
                  value: prefs.tournamentsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(tournamentsEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('Coach Bookings'),
                  subtitle:
                      const Text('Coaching confirmations & session reminders'),
                  value: prefs.coachesEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(coachesEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('Ground & Venue Bookings'),
                  subtitle:
                      const Text('Court booking confirmations & slot changes'),
                  value: prefs.groundsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(groundsEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('Marketplace Orders'),
                  subtitle: const Text(
                      'Order confirmation, shipment & delivery updates'),
                  value: prefs.marketplaceEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(marketplaceEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('AI Video Analysis'),
                  subtitle:
                      const Text('Report completion & biomechanics insights'),
                  value: prefs.videoAnalysisEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(videoAnalysisEnabled: val),
                        );
                  },
                ),
                SwitchListTile(
                  title: const Text('Sports News & Updates'),
                  subtitle:
                      const Text('National tournaments & regional sports news'),
                  value: prefs.sportsNewsEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(sportsNewsEnabled: val),
                        );
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Marketing & Promotional Alerts'),
                  subtitle: const Text(
                      'Special equipment offers & seasonal discounts'),
                  value: prefs.marketingEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(marketingEnabled: val),
                        );
                  },
                ),
                AppSpacing.gapLg,

                // Quiet Hours Section
                Text('Quiet Hours', style: AppTypography.h2),
                AppSpacing.gapXs,
                Text(
                  'Silence non-critical notifications during your sleep hours.',
                  style: AppTypography.caption,
                ),
                AppSpacing.gapMd,
                SwitchListTile(
                  title: const Text('Enable Quiet Hours'),
                  subtitle: Text(
                      'Mute non-urgent alerts between ${prefs.quietHours.startTime} and ${prefs.quietHours.endTime}'),
                  value: prefs.quietHours.enabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .updatePreferences(
                          prefs.copyWith(
                            quietHours: QuietHours(
                              enabled: val,
                              startTime: prefs.quietHours.startTime,
                              endTime: prefs.quietHours.endTime,
                            ),
                          ),
                        );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text('Error loading preferences: $err')),
      ),
    );
  }
}

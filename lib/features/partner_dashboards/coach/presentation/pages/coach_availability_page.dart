import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../presentation/providers/partner_providers.dart';
import '../../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../../core/localization/app_localizations.dart';
class CoachAvailabilityPage extends ConsumerWidget {
  const CoachAvailabilityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachId = ref.watch(currentUserProvider)?.id ?? '';
    final availAsync = ref.watch(coachAvailabilityProvider(coachId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Manage Coach Availability')),
      ),
      body: availAsync.when(
        data: (availabilities) {
          if (availabilities.isEmpty) {
            return Center(
                child: Text(context.tr('No recurring availability configured.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: availabilities.length,
            itemBuilder: (context, index) {
              final a = availabilities[index];
              final dayName = _getDayName(a.dayOfWeek);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: const Icon(Icons.access_time_filled_rounded,
                        color: AppColors.primary),
                  ),
                  title: Text(dayName, style: AppTypography.h3),
                  subtitle: Text(
                      context.tr('Working Hours: {startTime} - {endTime} ({timezone})', {'startTime': '${a.startTime}', 'endTime': '${a.endTime}', 'timezone': '${a.timezone}'}),
                      style: AppTypography.caption),
                  trailing: Switch(
                    value: true,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(context.tr('Availability updated for {dayName}.', {'dayName': '$dayName'}))),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text(context.tr('Error loading availability: {err}', {'err': '$err'}))),
      ),
    );
  }

  String _getDayName(int day) {
    switch (day) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Day $day';
    }
  }
}

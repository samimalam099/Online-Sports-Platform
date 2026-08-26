import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../academies/domain/entities/attendance_record.dart';
import '../../../academies/presentation/providers/academy_management_providers.dart';
import '../../domain/entities/coach_availability.dart';

class CoachManagementDashboardPage extends ConsumerWidget {
  const CoachManagementDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachId = ref.watch(activeCoachIdProvider);
    final availabilityAsync =
        ref.watch(coachWeeklyAvailabilityProvider(coachId));
    final certsAsync = ref.watch(coachCertificationsListProvider(coachId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coach Operations & Attendance Portal'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Verified Badge Header
            certsAsync.when(
              data: (certs) => Card(
                color: AppColors.primary,
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.verified_user_rounded,
                            color: AppColors.primary, size: 36),
                      ),
                      AppSpacing.gapMd,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('COACH SURESH KUMAR',
                                  style: AppTypography.subtitle1
                                      .copyWith(color: Colors.white)),
                              AppSpacing.gapXs,
                              const Icon(Icons.verified_rounded,
                                  color: Colors.blueAccent, size: 18),
                            ],
                          ),
                          Text('Head Coach • Apex Sports Academy',
                              style: AppTypography.caption
                                  .copyWith(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text('Error loading coach header: $err'),
            ),

            AppSpacing.gapLg,

            Text('Attendance Marking Quick Action',
                style: AppTypography.heading3),
            AppSpacing.gapSm,

            Card(
              child: ListTile(
                leading: const Icon(Icons.fact_check_rounded,
                    color: AppColors.primary),
                title: const Text('Morning Junior Badminton (12 Enrolled)'),
                subtitle: const Text('Session: Today 06:00 AM - 07:30 AM'),
                trailing: ElevatedButton(
                  onPressed: () async {
                    final dataSource =
                        ref.read(academyManagementDataSourceProvider);
                    await dataSource.markAttendance(
                      playerId: 'usr_101',
                      batchId: 'batch_101',
                      sessionId: 'sess_today',
                      status: AttendanceStatus.present,
                      markedBy: coachId,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Attendance marked present for usr_101!')),
                      );
                    }
                  },
                  child: const Text('Mark Present'),
                ),
              ),
            ),

            AppSpacing.gapLg,

            Text('Weekly Availability Schedule', style: AppTypography.heading3),
            AppSpacing.gapSm,

            availabilityAsync.when(
              data: (avails) {
                return Column(
                  children: avails.map<Widget>((CoachAvailability a) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.access_time_filled_rounded,
                            color: AppColors.primary),
                        title: Text(a.dayOfWeek),
                        subtitle: Text('${a.startTime} - ${a.endTime}'),
                        trailing: Chip(
                          label: Text(a.status.name.toUpperCase()),
                          backgroundColor: Colors.green.withAlpha(30),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading availability: $err'),
            ),
          ],
        ),
      ),
    );
  }
}

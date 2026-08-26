import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/attendance_record.dart';
import '../providers/academy_management_providers.dart';

class PlayerAcademyDashboardPage extends ConsumerWidget {
  const PlayerAcademyDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerId = ref.watch(activePlayerIdProvider);
    final academyId = ref.watch(activeAcademyIdProvider);
    final membershipsAsync = ref.watch(playerMembershipsProvider(playerId));
    final attendanceAsync = ref.watch(playerAttendanceProvider(playerId));
    final announcementsAsync =
        ref.watch(academyAnnouncementsProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Academy & Training'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Memberships', style: AppTypography.heading3),
            AppSpacing.gapSm,
            membershipsAsync.when(
              data: (memberships) {
                if (memberships.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: AppSpacing.insetAllLg,
                      child: Text(
                          'You are not currently enrolled in any academy batch.'),
                    ),
                  );
                }

                return Column(
                  children: memberships.map<Widget>((AcademyMembership m) {
                    return Card(
                      color: AppColors.primary,
                      child: Padding(
                        padding: AppSpacing.insetAllLg,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('APEX SPORTS ACADEMY',
                                    style: AppTypography.caption.copyWith(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold)),
                                Chip(
                                  label: Text(m.status.name.toUpperCase()),
                                  backgroundColor: Colors.white,
                                  labelStyle: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            AppSpacing.gapXs,
                            Text('Batch: Morning Junior Badminton',
                                style: AppTypography.subtitle1
                                    .copyWith(color: Colors.white)),
                            AppSpacing.gapSm,
                            Text(
                                'Valid until: ${m.endDate.toString().split(' ')[0]}',
                                style: AppTypography.caption
                                    .copyWith(color: Colors.white70)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading memberships: $err'),
            ),
            AppSpacing.gapLg,
            Text('My Attendance History', style: AppTypography.heading3),
            AppSpacing.gapSm,
            attendanceAsync.when(
              data: (records) {
                if (records.isEmpty) {
                  return const Center(
                      child: Text('No attendance records logged yet.'));
                }

                return Column(
                  children: records.map<Widget>((AttendanceRecord r) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.check_circle_rounded,
                            color: Colors.green),
                        title: Text('Session ID: ${r.sessionId}'),
                        subtitle: Text(
                            'Status: ${r.status.name.toUpperCase()} • Marked by Coach'),
                        trailing: Text(r.markedAt.toString().split(' ')[0]),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading attendance: $err'),
            ),
            AppSpacing.gapLg,
            Text('Academy Announcements', style: AppTypography.heading3),
            AppSpacing.gapSm,
            announcementsAsync.when(
              data: (anns) {
                return Column(
                  children: anns.map<Widget>((AcademyAnnouncement a) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.campaign_rounded,
                            color: AppColors.primary),
                        title: Text(a.title),
                        subtitle: Text(a.content),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading announcements: $err'),
            ),
          ],
        ),
      ),
    );
  }
}

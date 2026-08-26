import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../domain/entities/attendance_record.dart';
import '../../../presentation/providers/partner_providers.dart';

class AcademyAttendancePage extends ConsumerStatefulWidget {
  const AcademyAttendancePage({super.key});

  @override
  ConsumerState<AcademyAttendancePage> createState() =>
      _AcademyAttendancePageState();
}

class _AcademyAttendancePageState extends ConsumerState<AcademyAttendancePage> {
  final String _academyId = 'acad_1';
  final String _batchId = 'batch_1';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(academyAttendanceProvider.notifier).loadAttendance(
            academyId: _academyId,
            batchId: _batchId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceAsync = ref.watch(academyAttendanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Academy Attendance'),
      ),
      body: Column(
        children: [
          Container(
            padding: AppSpacing.insetAllMd,
            color: AppColors.primary.withAlpha(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Batch: Morning Elite Cricket Batch',
                    style: AppTypography.h3),
                Text(DateTime.now().toString().substring(0, 10),
                    style: AppTypography.caption),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: attendanceAsync.when(
              data: (records) {
                return ListView(
                  padding: AppSpacing.insetAllMd,
                  children: [
                    Card(
                      child: ListTile(
                        title: const Text('Rohan Sharma'),
                        subtitle: const Text('Player ID: usr_player_1'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () {
                                final record = AttendanceRecord(
                                  id: 'att_${DateTime.now().millisecondsSinceEpoch}',
                                  academyId: _academyId,
                                  batchId: _batchId,
                                  playerId: 'usr_player_1',
                                  sessionId: 'sess_today',
                                  status: AttendanceStatus.present,
                                  markedAt: DateTime.now(),
                                  markedBy: 'usr_academy_mgr_1',
                                );
                                ref
                                    .read(academyAttendanceProvider.notifier)
                                    .markAttendance(record);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Attendance marked Present for Rohan.')),
                                );
                              },
                              child: const Text('Present'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              onPressed: () {
                                final record = AttendanceRecord(
                                  id: 'att_${DateTime.now().millisecondsSinceEpoch}',
                                  academyId: _academyId,
                                  batchId: _batchId,
                                  playerId: 'usr_player_1',
                                  sessionId: 'sess_today',
                                  status: AttendanceStatus.absent,
                                  markedAt: DateTime.now(),
                                  markedBy: 'usr_academy_mgr_1',
                                );
                                ref
                                    .read(academyAttendanceProvider.notifier)
                                    .markAttendance(record);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Attendance marked Absent for Rohan.')),
                                );
                              },
                              child: const Text('Absent'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading attendance: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

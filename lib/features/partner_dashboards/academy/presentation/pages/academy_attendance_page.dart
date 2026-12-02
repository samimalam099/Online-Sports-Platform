import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../domain/entities/attendance_record.dart';
import '../../../presentation/providers/partner_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class AcademyAttendancePage extends ConsumerStatefulWidget {
  const AcademyAttendancePage({super.key});

  @override
  ConsumerState<AcademyAttendancePage> createState() =>
      _AcademyAttendancePageState();
}

class _AcademyAttendancePageState extends ConsumerState<AcademyAttendancePage> {
  final String _academyId = 'acad_1';
  String _selectedBatchId = 'batch_1';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _loadAttendance();
    });
  }

  void _loadAttendance() {
    ref.read(academyAttendanceProvider.notifier).loadAttendance(
          academyId: _academyId,
          batchId: _selectedBatchId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final batchesAsync = ref.watch(academyBatchesProvider(_academyId));
    final membershipsAsync = ref.watch(academyMembershipsProvider(_academyId));
    final attendanceAsync = ref.watch(academyAttendanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Mark Academy Attendance')),
      ),
      body: Column(
        children: [
          // Batch Selector Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                const Icon(Icons.school_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: batchesAsync.when(
                    data: (batches) {
                      return DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBatchId,
                          isExpanded: true,
                          items: batches.map((b) {
                            return DropdownMenuItem(
                              value: b.id,
                              child: Text(
                                b.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null && val != _selectedBatchId) {
                              setState(() {
                                _selectedBatchId = val;
                              });
                              _loadAttendance();
                            }
                          },
                        ),
                      );
                    },
                    loading: () => Text(context.tr('Loading batches...')),
                    error: (_, __) => Text(context.tr('Error loading batches')),
                  ),
                ),
                Text(
                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Enrolled Students & Attendance Matrix
          Expanded(
            child: membershipsAsync.when(
              data: (memberships) {
                final batchStudents =
                    memberships.where((m) => m.batchId == _selectedBatchId).toList();

                if (batchStudents.isEmpty) {
                  return Center(
                    child: Text(context.tr('No enrolled students in this batch.')),
                  );
                }

                return attendanceAsync.when(
                  data: (records) {
                    final recordMap = {for (final r in records) r.playerId: r};

                    final presentCount = batchStudents
                        .where((s) =>
                            recordMap[s.playerId]?.status == AttendanceStatus.present)
                        .length;
                    final absentCount = batchStudents
                        .where((s) =>
                            recordMap[s.playerId]?.status == AttendanceStatus.absent)
                        .length;

                    return Column(
                      children: [
                        // Quick Action Header & Summary
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  _buildBadge(
                                      '$presentCount Present', Colors.green),
                                  const SizedBox(width: 6),
                                  _buildBadge(
                                      '$absentCount Absent', Colors.red),
                                  const SizedBox(width: 6),
                                  _buildBadge(
                                      '${batchStudents.length} Total', Colors.grey),
                                ],
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 11),
                                ),
                                icon: const Icon(Icons.done_all_rounded, size: 16),
                                label: Text(context.tr('Mark All Present')),
                                onPressed: () async {
                                  final now = DateTime.now();
                                  final bulk = batchStudents.map((s) {
                                    return AttendanceRecord(
                                      id: 'att_${s.playerId}_${now.millisecondsSinceEpoch}',
                                      academyId: _academyId,
                                      batchId: _selectedBatchId,
                                      playerId: s.playerId,
                                      sessionId: 'sess_today',
                                      status: AttendanceStatus.present,
                                      markedAt: now,
                                      markedBy: 'usr_academy_mgr_1',
                                    );
                                  }).toList();

                                  await ref
                                      .read(academyAttendanceProvider.notifier)
                                      .markBulkAttendance(
                                        academyId: _academyId,
                                        batchId: _selectedBatchId,
                                        records: bulk,
                                      );

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            context.tr('All students marked present!')),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),

                        // Student Items List
                        Expanded(
                          child: ListView.separated(
                            padding: AppSpacing.insetAllMd,
                            itemCount: batchStudents.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final student = batchStudents[index];
                              final currentRecord = recordMap[student.playerId];
                              final status = currentRecord?.status;

                              return Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: status == AttendanceStatus.present
                                        ? Colors.green.withAlpha(80)
                                        : status == AttendanceStatus.absent
                                            ? Colors.red.withAlpha(80)
                                            : Colors.grey.withAlpha(50),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            AppColors.primary.withAlpha(20),
                                        child: Text(
                                          student.playerName.isNotEmpty
                                              ? student.playerName[0]
                                              : 'P',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student.playerName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              context.tr('ID: {playerId}', {'playerId': '${student.playerId}'}),
                                              style: AppTypography.caption,
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Attendance status buttons
                                      _buildStatusButton(
                                        label: 'P',
                                        isSelected:
                                            status == AttendanceStatus.present,
                                        activeColor: Colors.green,
                                        onTap: () => _updateStudentStatus(
                                            student.playerId,
                                            AttendanceStatus.present),
                                      ),
                                      const SizedBox(width: 6),
                                      _buildStatusButton(
                                        label: 'A',
                                        isSelected:
                                            status == AttendanceStatus.absent,
                                        activeColor: Colors.red,
                                        onTap: () => _updateStudentStatus(
                                            student.playerId,
                                            AttendanceStatus.absent),
                                      ),
                                      const SizedBox(width: 6),
                                      _buildStatusButton(
                                        label: 'L',
                                        isSelected:
                                            status == AttendanceStatus.late,
                                        activeColor: Colors.orange,
                                        onTap: () => _updateStudentStatus(
                                            student.playerId,
                                            AttendanceStatus.late),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) =>
                      Center(child: Text(context.tr('Error loading attendance: {err}', {'err': '$err'}))),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(context.tr('Error loading students: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : activeColor.withAlpha(15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? activeColor : activeColor.withAlpha(40),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : activeColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _updateStudentStatus(String playerId, AttendanceStatus status) {
    final record = AttendanceRecord(
      id: 'att_${playerId}_${DateTime.now().millisecondsSinceEpoch}',
      academyId: _academyId,
      batchId: _selectedBatchId,
      playerId: playerId,
      sessionId: 'sess_today',
      status: status,
      markedAt: DateTime.now(),
      markedBy: 'usr_academy_mgr_1',
    );
    ref.read(academyAttendanceProvider.notifier).markAttendance(record);
  }
}


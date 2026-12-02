import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/academy_system_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/attendance_record.dart';

import '../../../../core/localization/app_localizations.dart';
class MyAttendancePage extends ConsumerWidget {
  const MyAttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserProvider)?.id ?? '';
    final attendanceAsync =
        ref.watch(playerAttendanceRecordsProvider(currentUserId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('My Attendance Dashboard'))),
      body: attendanceAsync.when(
        data: (records) {
          final total = records.length;
          final present =
              records.where((r) => r.status == AttendanceStatus.present).length;
          final percentage = total > 0
              ? ((present / total) * 100).toStringAsFixed(1)
              : '100.0';

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.blue.shade50,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetric('Total Sessions', total.toString()),
                    _buildMetric('Present', present.toString()),
                    _buildMetric('Attendance', '$percentage%'),
                  ],
                ),
              ),
              Expanded(
                child: records.isEmpty
                    ? Center(child: Text(context.tr('No attendance records logged.')))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: records.length,
                        itemBuilder: (context, index) {
                          final r = records[index];
                          return ListTile(
                            leading: Icon(
                              r.status == AttendanceStatus.present
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: r.status == AttendanceStatus.present
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            title: Text(context.tr('Session: {sessionId}', {'sessionId': '${r.sessionId}'})),
                            subtitle: Text(
                                'Marked by ${r.markedBy} on ${r.markedAt.toString().split(" ")[0]}'),
                            trailing: Text(
                              r.status.name.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: r.status == AttendanceStatus.present
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          );
                        },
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

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}

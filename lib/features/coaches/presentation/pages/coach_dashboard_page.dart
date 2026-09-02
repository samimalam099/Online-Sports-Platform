import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../academies/domain/entities/attendance_record.dart';
import '../../../academies/presentation/providers/academy_system_providers.dart';

class CoachDashboardPage extends ConsumerWidget {
  const CoachDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coach Management Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: const ListTile(
              leading: Icon(Icons.sports, size: 36, color: Colors.blue),
              title: Text('Coach Suresh Kumar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('Apex Sports Academy • BWF Level 2'),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Assigned Batches & Attendance',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Morning Junior Badminton'),
              subtitle: const Text(
                  'Mon, Wed, Fri • 06:00 AM - 07:30 AM (12 Players)'),
              trailing: ElevatedButton(
                onPressed: () async {
                  final repo = ref.read(attendanceRepoProvider);
                  await repo.markAttendance(
                    sessionId: 'sess_badminton_mon',
                    playerId: 'usr_101',
                    status: AttendanceStatus.present,
                    markedBy: 'coach_1',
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
        ],
      ),
    );
  }
}

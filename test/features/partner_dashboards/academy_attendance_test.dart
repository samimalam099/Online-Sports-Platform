import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/attendance_record.dart';
import 'package:sports_platform/features/partner_dashboards/data/datasources/partner_local_data_source.dart';

void main() {
  group('Academy Attendance Tests', () {
    late PartnerLocalDataSource dataSource;

    setUp(() {
      dataSource = PartnerLocalDataSource();
    });

    test('getAttendance returns records and markAttendance stores record',
        () async {
      final initial = await dataSource.getAttendance(
        academyId: 'acad_1',
        batchId: 'batch_1',
      );
      expect(initial.isNotEmpty, isTrue);

      final newRecord = AttendanceRecord(
        id: 'att_test_1',
        academyId: 'acad_1',
        batchId: 'batch_1',
        playerId: 'usr_player_2',
        sessionId: 'sess_test',
        status: AttendanceStatus.present,
        markedAt: DateTime.now(),
        markedBy: 'usr_mgr_1',
      );

      await dataSource.markAttendance(newRecord);
      final updated = await dataSource.getAttendance(
        academyId: 'acad_1',
        batchId: 'batch_1',
      );
      expect(updated.length, equals(initial.length + 1));
    });
  });
}

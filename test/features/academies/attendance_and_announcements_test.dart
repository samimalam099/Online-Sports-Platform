import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/domain/entities/attendance_record.dart';

void main() {
  group('Attendance & Announcements Tests', () {
    late AcademyManagementLocalDataSource dataSource;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
    });

    test('markAttendance appends attendance record with authorized marker ID',
        () async {
      final record = await dataSource.markAttendance(
        playerId: 'usr_101',
        batchId: 'batch_101',
        sessionId: 'sess_badminton_wed',
        status: AttendanceStatus.present,
        markedBy: 'coach_1',
      );

      expect(record.status, equals(AttendanceStatus.present));
      expect(record.markedBy, equals('coach_1'));

      final attendanceList = await dataSource.getPlayerAttendance('usr_101');
      expect(attendanceList.any((a) => a.sessionId == 'sess_badminton_wed'),
          isTrue);
    });

    test('getAnnouncements returns active academy announcements', () async {
      final anns = await dataSource.getAnnouncements('academy_101');

      expect(anns.isNotEmpty, isTrue);
      expect(anns.first.title, contains('Tournament Selection'));
    });
  });
}

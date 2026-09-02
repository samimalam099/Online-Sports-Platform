import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/attendance_repository_impl.dart';
import 'package:sports_platform/features/academies/data/repositories/training_session_repository_impl.dart';
import 'package:sports_platform/features/academies/domain/entities/attendance_record.dart';

void main() {
  group('Training Sessions & Attendance Dashboard Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late TrainingSessionRepositoryImpl sessionRepo;
    late AttendanceRepositoryImpl attendanceRepo;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      sessionRepo = TrainingSessionRepositoryImpl(dataSource);
      attendanceRepo = AttendanceRepositoryImpl(dataSource);
    });

    test('bookTrainingSession reserves seat and increments session count',
        () async {
      final res = await sessionRepo.bookTrainingSession(
        sessionId: 'sess_badminton_mon',
        playerId: 'usr_101',
        membershipId: 'mem_101',
      );
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull, isNotNull);

      final updatedSession =
          await sessionRepo.getSessionById('sess_badminton_mon');
      expect(updatedSession.dataOrNull!.currentEnrolled, equals(13));
    });

    test(
        'markAttendance logs present record and getAttendanceForPlayer retrieves it',
        () async {
      final markRes = await attendanceRepo.markAttendance(
        sessionId: 'sess_badminton_mon',
        playerId: 'usr_101',
        status: AttendanceStatus.present,
        markedBy: 'coach_1',
      );

      expect(markRes.isSuccess, isTrue);

      final historyRes = await attendanceRepo.getAttendanceForPlayer('usr_101');
      expect(historyRes.isSuccess, isTrue);
      expect(historyRes.dataOrNull!.length, greaterThanOrEqualTo(2));
    });
  });
}

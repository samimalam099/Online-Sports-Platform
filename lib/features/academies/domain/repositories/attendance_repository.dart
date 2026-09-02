import '../../../../core/utils/result.dart';
import '../entities/attendance_record.dart';

abstract class AttendanceRepository {
  Future<Result<List<AttendanceRecord>>> getAttendanceForPlayer(
      String playerId);
  Future<Result<List<AttendanceRecord>>> getAttendanceForSession(
      String sessionId);
  Future<Result<AttendanceRecord>> markAttendance({
    required String sessionId,
    required String playerId,
    required AttendanceStatus status,
    required String markedBy,
  });
}

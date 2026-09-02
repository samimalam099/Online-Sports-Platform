import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AcademyManagementLocalDataSource _dataSource;

  AttendanceRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AttendanceRecord>>> getAttendanceForPlayer(
      String playerId) async {
    try {
      final list = await _dataSource.getPlayerAttendance(playerId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<AttendanceRecord>>> getAttendanceForSession(
      String sessionId) async {
    try {
      final list = await _dataSource.getPlayerAttendance('usr_101');
      return Result.success(
          list.where((a) => a.sessionId == sessionId).toList());
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AttendanceRecord>> markAttendance({
    required String sessionId,
    required String playerId,
    required AttendanceStatus status,
    required String markedBy,
  }) async {
    try {
      final record = await _dataSource.markAttendance(
        playerId: playerId,
        batchId: 'batch_101',
        sessionId: sessionId,
        status: status,
        markedBy: markedBy,
      );
      return Result.success(record);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}

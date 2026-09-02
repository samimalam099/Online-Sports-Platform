import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/training_session.dart';
import '../../domain/repositories/training_session_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class TrainingSessionRepositoryImpl implements TrainingSessionRepository {
  final AcademyManagementLocalDataSource _dataSource;

  TrainingSessionRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<TrainingSession>>> getSessionsForAcademy(
    String academyId, {
    String? batchId,
    DateTime? date,
  }) async {
    try {
      final sessions =
          await _dataSource.getTrainingSessions(academyId, batchId: batchId);
      return Result.success(sessions);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<TrainingSession?>> getSessionById(String sessionId) async {
    try {
      final sessions = await _dataSource.getTrainingSessions('academy_101');
      try {
        return Result.success(sessions.firstWhere((s) => s.id == sessionId));
      } catch (_) {
        return Result.success(null);
      }
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<TrainingSessionBooking>> bookTrainingSession({
    required String sessionId,
    required String playerId,
    required String membershipId,
  }) async {
    try {
      final booking = await _dataSource.bookTrainingSession(
        sessionId: sessionId,
        playerId: playerId,
        membershipId: membershipId,
      );
      return Result.success(booking);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> cancelSessionBooking(String bookingId) async {
    return Result.success(true);
  }
}

import '../../../../core/utils/result.dart';
import '../entities/training_session.dart';

abstract class TrainingSessionRepository {
  Future<Result<List<TrainingSession>>> getSessionsForAcademy(
    String academyId, {
    String? batchId,
    DateTime? date,
  });
  Future<Result<TrainingSession?>> getSessionById(String sessionId);
  Future<Result<TrainingSessionBooking>> bookTrainingSession({
    required String sessionId,
    required String playerId,
    required String membershipId,
  });
  Future<Result<bool>> cancelSessionBooking(String bookingId);
}

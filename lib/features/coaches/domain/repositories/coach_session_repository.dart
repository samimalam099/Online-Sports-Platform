import '../../../../core/utils/result.dart';
import '../entities/coach_booking.dart';

abstract class CoachSessionRepository {
  Future<Result<CoachBooking>> bookCoachSession({
    required String coachId,
    required String playerId,
    required String sportId,
    required String date,
    required String startTime,
    required String endTime,
    required double price,
    String? venueId,
  });
  Future<Result<List<CoachBooking>>> getPlayerCoachSessions(String playerId);
  Future<Result<List<CoachBooking>>> getCoachSessions(String coachId);
}

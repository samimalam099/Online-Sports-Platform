import '../../../../core/utils/result.dart';
import '../entities/coach_availability.dart';

abstract class CoachAvailabilityRepository {
  Future<Result<List<CoachAvailability>>> getCoachAvailability(String coachId);
  Future<Result<bool>> updateCoachAvailability(
    String coachId,
    List<CoachAvailability> availabilities,
  );
}

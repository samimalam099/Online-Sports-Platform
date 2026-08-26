import '../entities/coach.dart';
import '../entities/coach_enums.dart';
import '../entities/coach_filter.dart';
import '../entities/coach_review.dart';

abstract class CoachRepository {
  Future<List<Coach>> getCoaches({
    CoachFilter? filter,
    CoachSortOption sortOption = CoachSortOption.recommended,
    double? userLat,
    double? userLng,
  });

  Future<Coach?> getCoachById(String id);

  Future<List<CoachReview>> getCoachReviews(String coachId);

  Future<bool> reportCoach({
    required String coachId,
    required String userId,
    required ReportCategory category,
    required String description,
  });
}

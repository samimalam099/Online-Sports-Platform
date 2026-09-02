import '../../../../core/utils/result.dart';
import '../entities/coach_review.dart';

abstract class CoachReviewRepository {
  Future<Result<List<CoachReview>>> getReviewsForCoach(String coachId);
  Future<Result<CoachReview>> addCoachReview({
    required String coachId,
    required String userId,
    required double rating,
    required String comment,
    String? academyId,
    String? bookingId,
  });
}

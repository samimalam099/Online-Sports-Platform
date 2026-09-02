import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../academies/data/datasources/academy_management_local_data_source.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/repositories/coach_review_repository.dart';

class CoachReviewRepositoryImpl implements CoachReviewRepository {
  final AcademyManagementLocalDataSource _dataSource;

  CoachReviewRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<CoachReview>>> getReviewsForCoach(String coachId) async {
    try {
      final list = await _dataSource.getCoachReviews(coachId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<CoachReview>> addCoachReview({
    required String coachId,
    required String userId,
    required double rating,
    required String comment,
    String? academyId,
    String? bookingId,
  }) async {
    try {
      final review = CoachReview(
        id: 'crv_${DateTime.now().millisecondsSinceEpoch}',
        coachId: coachId,
        userId: userId,
        academyId: academyId,
        bookingId: bookingId,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
      final saved = await _dataSource.addCoachReview(review);
      return Result.success(saved);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}

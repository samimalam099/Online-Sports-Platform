import '../../../../core/utils/result.dart';
import '../entities/sport_entity.dart';
import '../repositories/sports_repository.dart';

class GetRecommendedSportsUseCase {
  final SportsRepository _repository;

  GetRecommendedSportsUseCase(this._repository);

  Future<Result<List<SportEntity>>> call({List<String>? userPreferredSports}) {
    return _repository.getRecommendedSports(
        userPreferredSports: userPreferredSports);
  }
}

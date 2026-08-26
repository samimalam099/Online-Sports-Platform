import '../../../../core/utils/result.dart';
import '../entities/sport_entity.dart';
import '../repositories/sports_repository.dart';

class GetPopularSportsUseCase {
  final SportsRepository _repository;

  GetPopularSportsUseCase(this._repository);

  Future<Result<List<SportEntity>>> call() {
    return _repository.getPopularSports();
  }
}

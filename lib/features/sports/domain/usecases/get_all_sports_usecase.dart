import '../../../../core/utils/result.dart';
import '../entities/sport_entity.dart';
import '../repositories/sports_repository.dart';

class GetAllSportsUseCase {
  final SportsRepository _repository;

  GetAllSportsUseCase(this._repository);

  Future<Result<List<SportEntity>>> call() {
    return _repository.getAllSports();
  }
}

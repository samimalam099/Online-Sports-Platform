import '../../../../core/utils/result.dart';
import '../entities/sport_entity.dart';
import '../repositories/sports_repository.dart';

class SearchSportsUseCase {
  final SportsRepository _repository;

  SearchSportsUseCase(this._repository);

  Future<Result<List<SportEntity>>> call(String query) {
    return _repository.searchSports(query);
  }
}

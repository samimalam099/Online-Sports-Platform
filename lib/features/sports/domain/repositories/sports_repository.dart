import '../../../../core/utils/result.dart';
import '../entities/sport_category.dart';
import '../entities/sport_entity.dart';

abstract class SportsRepository {
  Future<Result<List<SportEntity>>> getAllSports();
  Future<Result<List<SportEntity>>> getPopularSports();
  Future<Result<List<SportEntity>>> searchSports(String query);
  Future<Result<List<SportEntity>>> filterSports(SportCategory category);
  Future<Result<SportEntity?>> getSportById(String id);
  Future<Result<List<SportEntity>>> getRecommendedSports(
      {List<String>? userPreferredSports});
}

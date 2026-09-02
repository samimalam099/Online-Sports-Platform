import '../../../../core/utils/result.dart';
import '../entities/academy_entity.dart';
import '../entities/academy_sort_option.dart';

abstract class AcademyRepository {
  Future<Result<List<AcademyEntity>>> getAcademies({
    double? userLat,
    double? userLng,
    double radiusKm = 50,
    String? sport,
    List<String>? sports,
    String? searchQuery,
    bool? verifiedOnly,
    double? minRating,
    String? priceRange,
    AcademySortOption? sortOption,
    Set<AcademySortOption> sortOptions = const {AcademySortOption.recommended},
  });

  Future<Result<AcademyEntity?>> getAcademyById(String id);
  Future<Result<List<AcademyEntity>>> searchAcademies(String query);
}

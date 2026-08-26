import '../../../../core/utils/result.dart';
import '../entities/academy_entity.dart';
import '../entities/academy_sort_option.dart';
import '../repositories/academy_repository.dart';

class GetAcademiesUseCase {
  final AcademyRepository _repository;

  GetAcademiesUseCase(this._repository);

  Future<Result<List<AcademyEntity>>> call({
    double? userLat,
    double? userLng,
    double radiusKm = 50,
    String? sport,
    String? searchQuery,
    bool? verifiedOnly,
    double? minRating,
    String? priceRange,
    AcademySortOption sortOption = AcademySortOption.recommended,
  }) {
    return _repository.getAcademies(
      userLat: userLat,
      userLng: userLng,
      radiusKm: radiusKm,
      sport: sport,
      searchQuery: searchQuery,
      verifiedOnly: verifiedOnly,
      minRating: minRating,
      priceRange: priceRange,
      sortOption: sortOption,
    );
  }
}

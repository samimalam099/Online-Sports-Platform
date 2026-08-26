import '../../../../core/utils/result.dart';
import '../entities/place_type.dart';
import '../entities/sports_place.dart';
import '../repositories/sports_place_repository.dart';

class GetNearbyPlacesUseCase {
  final SportsPlaceRepository _repository;

  GetNearbyPlacesUseCase(this._repository);

  Future<Result<List<SportsPlace>>> call({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
    String? sport,
    PlaceType? placeType,
    String? searchQuery,
  }) {
    return _repository.getNearbyPlaces(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
      sport: sport,
      placeType: placeType,
      searchQuery: searchQuery,
    );
  }
}

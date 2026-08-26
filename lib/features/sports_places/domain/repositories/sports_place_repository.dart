import '../../../../core/utils/result.dart';
import '../entities/place_type.dart';
import '../entities/sports_place.dart';

abstract class SportsPlaceRepository {
  Future<Result<List<SportsPlace>>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
    String? sport,
    PlaceType? placeType,
    String? searchQuery,
  });

  Future<Result<List<SportsPlace>>> searchPlaces(String query);
  Future<Result<SportsPlace?>> getPlaceById(String id);
}

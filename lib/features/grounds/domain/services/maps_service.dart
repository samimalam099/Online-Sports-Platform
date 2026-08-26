abstract class MapsService {
  Future<void> showMap({
    required double latitude,
    required double longitude,
    double zoom = 14.0,
  });

  Future<List<Map<String, dynamic>>> searchPlaces(String query);

  Future<String> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  });

  double calculateDistanceInKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  });

  Future<String> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

import 'dart:math';
import '../../domain/services/maps_service.dart';

class MockMapsService implements MapsService {
  @override
  Future<void> showMap({
    required double latitude,
    required double longitude,
    double zoom = 14.0,
  }) async {}

  @override
  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    return [
      {
        'name': 'Sawai Mansingh Sports Complex',
        'address': 'Jaipur, Rajasthan',
        'latitude': 26.8920,
        'longitude': 75.8050,
      },
    ];
  }

  @override
  Future<String> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final dist = calculateDistanceInKm(
      lat1: originLat,
      lon1: originLng,
      lat2: destLat,
      lon2: destLng,
    );
    return 'https://www.openstreetmap.org/directions?engine=fossgis_osrm_car&route=$originLat%2C$originLng%3B$destLat%2C$destLng (Est. Distance: ${dist.toStringAsFixed(1)} km)';
  }

  @override
  double calculateDistanceInKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  @override
  Future<String> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    return 'Jaipur, Rajasthan, India';
  }
}

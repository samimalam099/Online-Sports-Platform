import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart' hide DistanceCalculator;
import 'package:sports_platform/core/maps/directions_service.dart';
import 'package:sports_platform/core/maps/playxera_map_config.dart';

void main() {
  group('DirectionsService Tests', () {
    final service = DirectionsService();

    test('calculates route estimate between two coordinates', () async {
      const origin = LatLng(26.8920, 75.8050); // Tonk Road, Jaipur
      const destination = LatLng(26.9124, 75.7873); // Mansarovar / Central Jaipur

      final result = await service.getRoute(
        origin: origin,
        destination: destination,
        mode: TravelMode.driving,
      );

      expect(result.distanceKm, greaterThan(1.0));
      expect(result.durationMinutes, greaterThan(0));
      expect(result.polylinePoints, isNotEmpty);
      expect(result.googleMapsUrl, contains('google.com/maps/dir'));
      expect(result.googleMapsUrl, contains('travelmode=driving'));
    });

    test('supports bike and walking travel modes', () async {
      const origin = LatLng(26.8920, 75.8050);
      const destination = LatLng(26.9124, 75.7873);

      final bikeResult = await service.getRoute(
        origin: origin,
        destination: destination,
        mode: TravelMode.twoWheeler,
      );

      final walkResult = await service.getRoute(
        origin: origin,
        destination: destination,
        mode: TravelMode.walking,
      );

      expect(bikeResult.googleMapsUrl, contains('two_wheeler'));
      expect(walkResult.googleMapsUrl, contains('travelmode=walking'));
      expect(walkResult.durationMinutes, greaterThan(bikeResult.durationMinutes));
    });
  });

  group('PlayxeraMapConfig Tests', () {
    test('returns authentic Google Maps tile url', () {
      final streetUrl = PlayxeraMapConfig.getTileUrl(PlayxeraMapType.googleStreets);
      expect(streetUrl, contains('google.com'));
      expect(streetUrl, contains('lyrs=m'));

      final satelliteUrl = PlayxeraMapConfig.getTileUrl(PlayxeraMapType.googleSatellite);
      expect(satelliteUrl, contains('google.com'));
      expect(satelliteUrl, contains('lyrs=y'));
    });
  });
}

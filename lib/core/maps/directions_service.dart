import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart' hide DistanceCalculator;
import '../../app/config/env_config.dart';
import '../utils/distance_calculator.dart';

enum TravelMode {
  driving,
  twoWheeler,
  walking;

  String get displayName {
    switch (this) {
      case TravelMode.driving:
        return 'Car / Cab';
      case TravelMode.twoWheeler:
        return 'Bike / Scooter';
      case TravelMode.walking:
        return 'Walk';
    }
  }

  String get apiParam {
    switch (this) {
      case TravelMode.driving:
        return 'driving';
      case TravelMode.twoWheeler:
        return 'two_wheeler';
      case TravelMode.walking:
        return 'walking';
    }
  }

  String get osrmProfile {
    switch (this) {
      case TravelMode.driving:
      case TravelMode.twoWheeler:
        return 'driving';
      case TravelMode.walking:
        return 'foot';
    }
  }
}

class RouteResult {
  final LatLng origin;
  final LatLng destination;
  final TravelMode mode;
  final double distanceKm;
  final String distanceText;
  final int durationMinutes;
  final String durationText;
  final List<LatLng> polylinePoints;
  final String trafficStatus;
  final String googleMapsUrl;

  const RouteResult({
    required this.origin,
    required this.destination,
    required this.mode,
    required this.distanceKm,
    required this.distanceText,
    required this.durationMinutes,
    required this.durationText,
    required this.polylinePoints,
    required this.trafficStatus,
    required this.googleMapsUrl,
  });
}

class DirectionsService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  /// Calculates or fetches live directions between origin and destination
  Future<RouteResult> getRoute({
    required LatLng origin,
    required LatLng destination,
    TravelMode mode = TravelMode.driving,
  }) async {
    // 1. Try Backend /api/v1/locations/route first
    try {
      final backendUrl = '${EnvConfig.instance.apiBaseUrl}/locations/route';
      final res = await _dio.get(
        backendUrl,
        queryParameters: {
          'originLat': origin.latitude,
          'originLng': origin.longitude,
          'destLat': destination.latitude,
          'destLng': destination.longitude,
          'mode': mode.apiParam,
        },
      );

      if (res.statusCode == 200 && res.data != null) {
        final data = res.data['data'] ?? res.data;
        final dist = (data['distanceKm'] as num?)?.toDouble();
        if (dist != null && dist > 0) {
          final rawPolyline = data['polyline'] as List?;
          final points = <LatLng>[];
          if (rawPolyline != null) {
            for (final p in rawPolyline) {
              if (p is List && p.length >= 2) {
                points.add(LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()));
              }
            }
          }

          return RouteResult(
            origin: origin,
            destination: destination,
            mode: mode,
            distanceKm: dist,
            distanceText: (data['distanceText'] ?? '${dist.toStringAsFixed(1)} km').toString(),
            durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 1,
            durationText: (data['durationText'] ?? '').toString(),
            polylinePoints: points.isNotEmpty ? points : [origin, destination],
            trafficStatus: (data['trafficStatus'] ?? 'NORMAL').toString(),
            googleMapsUrl: (data['googleMapsUrl'] ?? '').toString(),
          );
        }
      }
    } catch (e) {
      debugPrint('[DirectionsService] Backend route failed: $e. Trying OSRM fallback.');
    }

    // 2. Try Open Source Routing Machine (OSRM) free public router
    try {
      final osrmUrl =
          'https://router.project-osrm.org/route/v1/${mode.osrmProfile}/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}?overview=full&geometries=geojson';
      final res = await _dio.get(osrmUrl);

      if (res.statusCode == 200 && res.data['routes'] is List && (res.data['routes'] as List).isNotEmpty) {
        final route = res.data['routes'][0];
        final distanceMeters = (route['distance'] as num).toDouble();
        final durationSeconds = (route['duration'] as num).toDouble();

        final distanceKm = distanceMeters / 1000.0;
        // Two-wheeler rides in India are slightly faster in traffic (~15% faster than car ETA)
        final effectiveDurationSec = mode == TravelMode.twoWheeler ? durationSeconds * 0.85 : durationSeconds;
        final durationMinutes = (effectiveDurationSec / 60.0).ceil();

        final coordinates = route['geometry']['coordinates'] as List;
        final points = coordinates.map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())).toList();

        final distanceText = DistanceCalculator.formatDistance(distanceKm);
        final durationText = durationMinutes < 60
            ? '$durationMinutes min'
            : '${durationMinutes ~/ 60}h ${durationMinutes % 60}m';

        final gmapsMode = mode == TravelMode.walking ? 'walking' : (mode == TravelMode.twoWheeler ? 'two_wheeler' : 'driving');
        final googleMapsUrl =
            'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&travelmode=$gmapsMode';

        return RouteResult(
          origin: origin,
          destination: destination,
          mode: mode,
          distanceKm: distanceKm,
          distanceText: distanceText,
          durationMinutes: durationMinutes,
          durationText: durationText,
          polylinePoints: points,
          trafficStatus: 'NORMAL',
          googleMapsUrl: googleMapsUrl,
        );
      }
    } catch (e) {
      debugPrint('[DirectionsService] OSRM router failed: $e. Using smart geometric estimation.');
    }

    // 3. Resilient Offline Haversine & Curvature Fallback
    final directDist = DistanceCalculator.calculateDistanceInKm(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );

    final roadFactor = mode == TravelMode.walking ? 1.15 : 1.3;
    final distanceKm = directDist * roadFactor;

    double speedKmH = 30;
    if (mode == TravelMode.twoWheeler) speedKmH = 35;
    if (mode == TravelMode.walking) speedKmH = 4.5;

    final durationHours = distanceKm / speedKmH;
    final durationMinutes = (durationHours * 60).clamp(1, 1440).round();

    // Generate smooth curve polyline points
    final points = <LatLng>[];
    const steps = 10;
    for (int i = 0; i <= steps; i++) {
      final frac = i / steps;
      final lat = origin.latitude + (destination.latitude - origin.latitude) * frac;
      final lng = origin.longitude + (destination.longitude - origin.longitude) * frac;
      points.add(LatLng(lat, lng));
    }

    final distanceText = DistanceCalculator.formatDistance(distanceKm);
    final durationText = durationMinutes < 60
        ? '$durationMinutes min'
        : '${durationMinutes ~/ 60}h ${durationMinutes % 60}m';

    final gmapsMode = mode == TravelMode.walking ? 'walking' : (mode == TravelMode.twoWheeler ? 'two_wheeler' : 'driving');
    final googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&travelmode=$gmapsMode';

    return RouteResult(
      origin: origin,
      destination: destination,
      mode: mode,
      distanceKm: distanceKm,
      distanceText: distanceText,
      durationMinutes: durationMinutes,
      durationText: durationText,
      polylinePoints: points,
      trafficStatus: 'NORMAL',
      googleMapsUrl: googleMapsUrl,
    );
  }
}

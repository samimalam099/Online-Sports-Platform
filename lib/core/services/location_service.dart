import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../data/india_locations_data.dart';
import '../utils/distance_calculator.dart';

enum LocationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  unknown,
}

class LocationData {
  final String city;
  final String state;
  final double? latitude;
  final double? longitude;
  final bool isMock;

  const LocationData({
    required this.city,
    required this.state,
    this.latitude,
    this.longitude,
    this.isMock = true,
  });

  String get displayName => '$city, $state';
}

abstract class LocationService {
  Future<LocationData> getCurrentLocation();
  Future<LocationPermissionStatus> getPermissionStatus();
  Future<LocationPermissionStatus> requestPermission();
}

class AppLocationServiceImpl implements LocationService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 4),
    receiveTimeout: const Duration(seconds: 4),
    headers: {
      if (!kIsWeb) 'User-Agent': 'PlayXeraSportsApp/1.0',
    },
  ));

  @override
  Future<LocationData> getCurrentLocation() async {
    // 1. Try real GPS via Geolocator
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (serviceEnabled &&
          (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always)) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 5),
        );

        final lat = position.latitude;
        final lng = position.longitude;

        // Free reverse geocoding via OpenStreetMap Nominatim
        String city = '';
        String state = '';

        try {
          final res = await _dio.get(
            'https://nominatim.openstreetmap.org/reverse',
            queryParameters: {
              'lat': lat,
              'lon': lng,
              'format': 'json',
            },
          );
          if (res.data is Map) {
            final addr = res.data['address'] as Map?;
            city = (addr?['city'] ??
                    addr?['town'] ??
                    addr?['village'] ??
                    addr?['county'] ??
                    addr?['state_district'] ??
                    '')
                .toString();
            state = (addr?['state'] ?? '').toString();
          }
        } catch (_) {}

        if (city.isEmpty) {
          final closest = _findClosestLocation(lat, lng);
          city = closest.city;
          state = closest.state;
        }

        return LocationData(
          city: city.isNotEmpty ? city : 'Jaipur',
          state: state.isNotEmpty ? state : 'Rajasthan',
          latitude: lat,
          longitude: lng,
          isMock: false,
        );
      }
    } catch (_) {}

    // 2. Fallback to free IP Geolocation (Zero API keys, 100% free)
    try {
      final ipRes = await _dio.get('http://ip-api.com/json');
      if (ipRes.data is Map && ipRes.data['status'] == 'success') {
        final data = ipRes.data as Map;
        return LocationData(
          city: (data['city'] ?? 'Jaipur').toString(),
          state: (data['regionName'] ?? 'Rajasthan').toString(),
          latitude: (data['lat'] as num?)?.toDouble() ?? 26.9124,
          longitude: (data['lon'] as num?)?.toDouble() ?? 75.7873,
          isMock: false,
        );
      }
    } catch (_) {}

    // 3. Fallback default
    return const LocationData(
      city: 'Jaipur',
      state: 'Rajasthan',
      latitude: 26.9124,
      longitude: 75.7873,
      isMock: true,
    );
  }

  ({String city, String state}) _findClosestLocation(double lat, double lng) {
    double minDistance = double.infinity;
    String bestCity = 'Jaipur';
    String bestState = 'Rajasthan';

    IndiaLocationsData.stateCoordinates.forEach((st, coords) {
      final d = DistanceCalculator.calculateDistanceInKm(
          lat, lng, coords.lat, coords.lng);
      if (d < minDistance) {
        minDistance = d;
        bestCity = st;
        bestState = st;
      }
    });

    return (city: bestCity, state: bestState);
  }

  @override
  Future<LocationPermissionStatus> getPermissionStatus() async {
    try {
      final p = await Geolocator.checkPermission();
      switch (p) {
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          return LocationPermissionStatus.granted;
        case LocationPermission.denied:
          return LocationPermissionStatus.denied;
        case LocationPermission.deniedForever:
          return LocationPermissionStatus.permanentlyDenied;
        case LocationPermission.unableToDetermine:
          return LocationPermissionStatus.unknown;
      }
    } catch (_) {
      return LocationPermissionStatus.unknown;
    }
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    try {
      final p = await Geolocator.requestPermission();
      switch (p) {
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          return LocationPermissionStatus.granted;
        case LocationPermission.denied:
          return LocationPermissionStatus.denied;
        case LocationPermission.deniedForever:
          return LocationPermissionStatus.permanentlyDenied;
        case LocationPermission.unableToDetermine:
          return LocationPermissionStatus.unknown;
      }
    } catch (_) {
      return LocationPermissionStatus.unknown;
    }
  }
}

class MockLocationService implements LocationService {
  @override
  Future<LocationData> getCurrentLocation() async {
    return const LocationData(
      city: 'Jaipur',
      state: 'Rajasthan',
      latitude: 26.9124,
      longitude: 75.7873,
      isMock: true,
    );
  }

  @override
  Future<LocationPermissionStatus> getPermissionStatus() async {
    return LocationPermissionStatus.granted;
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    return LocationPermissionStatus.granted;
  }
}

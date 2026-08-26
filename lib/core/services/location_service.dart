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

class MockLocationService implements LocationService {
  @override
  Future<LocationData> getCurrentLocation() async {
    await Future.delayed(const Duration(milliseconds: 200));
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

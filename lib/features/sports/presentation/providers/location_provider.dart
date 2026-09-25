import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return AppLocationServiceImpl();
});

/// Default device/initial location provider
final initialLocationProvider = FutureProvider<LocationData>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return await service.getCurrentLocation();
});

/// User selected location (overrides initial location when user picks a city)
final userLocationProvider = StateProvider<LocationData?>((ref) => null);

/// Main location provider used across the app
final locationProvider = FutureProvider<LocationData>((ref) async {
  final manualLocation = ref.watch(userLocationProvider);
  if (manualLocation != null) {
    return manualLocation;
  }
  return ref.watch(initialLocationProvider.future);
});

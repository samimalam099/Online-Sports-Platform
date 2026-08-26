import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return MockLocationService();
});

final locationProvider = FutureProvider<LocationData>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return await service.getCurrentLocation();
});

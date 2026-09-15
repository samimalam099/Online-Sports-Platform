import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/google_places_remote_data_source.dart';

final googlePlacesRemoteDataSourceProvider =
    Provider<GooglePlacesRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GooglePlacesRemoteDataSourceImpl(apiClient);
});

final selectedMapSportFilterProvider = StateProvider<String>((ref) => 'Cricket');
final selectedMapRadiusFilterProvider = StateProvider<double>((ref) => 5.0);
final manualSearchLocationQueryProvider = StateProvider<String>((ref) => '');

final selectedCenterLocationProvider =
    StateProvider<Map<String, double>>((ref) => {
          'lat': 26.8920,
          'lng': 75.8050,
        });

final discoveredNearbyPlacesProvider =
    FutureProvider<List<DiscoveredPlaceModel>>((ref) async {
  final dataSource = ref.watch(googlePlacesRemoteDataSourceProvider);
  final coords = ref.watch(selectedCenterLocationProvider);
  final sport = ref.watch(selectedMapSportFilterProvider);
  final radius = ref.watch(selectedMapRadiusFilterProvider);
  final search = ref.watch(manualSearchLocationQueryProvider);

  final userLat = coords['lat'] ?? 26.8920;
  final userLng = coords['lng'] ?? 75.8050;

  return dataSource.getNearbyPlaces(
    latitude: userLat,
    longitude: userLng,
    radiusKm: radius,
    sport: sport,
    keyword: search,
  );
});

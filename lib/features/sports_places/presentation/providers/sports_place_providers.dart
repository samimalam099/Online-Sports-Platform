import 'google_places_providers.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/sports_place_local_data_source.dart';
import '../../data/repositories/sports_place_repository_impl.dart';
import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';
import '../../domain/repositories/sports_place_repository.dart';

enum MapDisplayMode { map, list }

final sportsPlaceLocalDataSourceProvider =
    Provider<SportsPlaceLocalDataSource>((ref) {
  return SportsPlaceLocalDataSourceImpl();
});

final sportsPlaceRepositoryProvider = Provider<SportsPlaceRepository>((ref) {
  final localDS = ref.watch(sportsPlaceLocalDataSourceProvider);
  final remoteDS = ref.watch(groundRemoteDataSourceProvider);
  final googleDS = ref.watch(googlePlacesRemoteDataSourceProvider);
  return SportsPlaceRepositoryImpl(
    localDataSource: localDS,
    remoteDataSource: remoteDS,
    googlePlacesRemoteDataSource: googleDS,
  );
});

final mapDisplayModeProvider =
    StateProvider<MapDisplayMode>((ref) => MapDisplayMode.map);

final selectedRadiusProvider = StateProvider<double>((ref) => double.infinity);

final selectedPlaceTypeFilterProvider =
    StateProvider<PlaceType>((ref) => PlaceType.all);

final selectedSportPlaceFilterProvider = StateProvider<String>((ref) => 'all');

final placeSearchQueryProvider = StateProvider<String>((ref) => '');

final selectedPlaceProvider = StateProvider<SportsPlace?>((ref) => null);

final nearbyPlacesProvider = FutureProvider<List<SportsPlace>>((ref) async {
  final repo = ref.watch(sportsPlaceRepositoryProvider);
  final locationAsync = ref.watch(locationProvider);
  final radius = ref.watch(selectedRadiusProvider);
  final placeType = ref.watch(selectedPlaceTypeFilterProvider);
  final sport = ref.watch(selectedSportPlaceFilterProvider);
  final query = ref.watch(placeSearchQueryProvider);

  final loc = locationAsync.valueOrNull;
  final lat = loc?.latitude ?? 26.9124;
  final lng = loc?.longitude ?? 75.7873;

  final result = await repo.getNearbyPlaces(
    latitude: lat,
    longitude: lng,
    radiusKm: radius,
    placeType: placeType,
    sport: sport == 'all' ? null : sport,
    searchQuery: query,
  );

  return result.fold(
    onSuccess: (places) => places,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

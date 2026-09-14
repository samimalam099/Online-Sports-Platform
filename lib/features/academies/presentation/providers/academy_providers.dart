import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/academy_local_data_source.dart';
import '../../data/datasources/academy_remote_data_source.dart';
import '../../data/repositories/academy_repository_impl.dart';
import '../../domain/entities/academy_entity.dart';
import '../../domain/entities/academy_sort_option.dart';
import '../../domain/repositories/academy_repository.dart';

final academyRemoteDataSourceProvider = Provider<AcademyRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AcademyRemoteDataSourceImpl(apiClient);
});

final academyLocalDataSourceProvider = Provider<AcademyLocalDataSource>((ref) {
  return AcademyLocalDataSourceImpl();
});

final academyRepositoryProvider = Provider<AcademyRepository>((ref) {
  final remoteDS = ref.watch(academyRemoteDataSourceProvider);
  return AcademyRepositoryImpl(remoteDataSource: remoteDS);
});

final academySearchQueryProvider = StateProvider<String>((ref) => '');

final academySelectedSportsProvider =
    StateProvider<Set<String>>((ref) => {'all'});

final academySportFilterProvider = StateProvider<String>((ref) => 'all');

final academySortOptionsProvider = StateProvider<Set<AcademySortOption>>(
    (ref) => {AcademySortOption.recommended});

final academyVerifiedOnlyFilterProvider = StateProvider<bool>((ref) => false);

final academyMinRatingFilterProvider = StateProvider<double?>((ref) => null);

final academyPriceRangeFilterProvider = StateProvider<String?>((ref) => null);

final filteredAcademiesProvider =
    FutureProvider<List<AcademyEntity>>((ref) async {
  final repo = ref.watch(academyRepositoryProvider);
  final locationAsync = ref.watch(locationProvider);
  final query = ref.watch(academySearchQueryProvider);
  final selectedSports = ref.watch(academySelectedSportsProvider);
  final singleSport = ref.watch(academySportFilterProvider);
  final sortOptions = ref.watch(academySortOptionsProvider);
  final verifiedOnly = ref.watch(academyVerifiedOnlyFilterProvider);
  final minRating = ref.watch(academyMinRatingFilterProvider);
  final priceRange = ref.watch(academyPriceRangeFilterProvider);

  final loc = locationAsync.valueOrNull;

  final sportsList = selectedSports.contains('all') || selectedSports.isEmpty
      ? (singleSport == 'all' ? null : [singleSport])
      : selectedSports.toList();

  final result = await repo.getAcademies(
    userLat: loc?.latitude ?? 26.9124,
    userLng: loc?.longitude ?? 75.7873,
    searchQuery: query,
    sports: sportsList,
    verifiedOnly: verifiedOnly,
    minRating: minRating,
    priceRange: priceRange,
    sortOptions: sortOptions,
  );

  return result.fold(
    onSuccess: (list) => list,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

final academyDetailProvider =
    FutureProvider.family<AcademyEntity?, String>((ref, id) async {
  final repo = ref.watch(academyRepositoryProvider);
  final result = await repo.getAcademyById(id);
  return result.fold(
    onSuccess: (data) => data,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/datasources/sports_local_data_source.dart';
import '../../data/repositories/sports_repository_impl.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';
import '../../domain/repositories/sports_repository.dart';

final sportsLocalDataSourceProvider = Provider<SportsLocalDataSource>((ref) {
  return SportsLocalDataSourceImpl();
});

final sportsRepositoryProvider = Provider<SportsRepository>((ref) {
  final localDS = ref.watch(sportsLocalDataSourceProvider);
  return SportsRepositoryImpl(localDataSource: localDS);
});

final allSportsProvider = FutureProvider<List<SportEntity>>((ref) async {
  final repo = ref.watch(sportsRepositoryProvider);
  final result = await repo.getAllSports();
  return result.fold(
    onSuccess: (data) => data,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

final popularSportsProvider = FutureProvider<List<SportEntity>>((ref) async {
  final repo = ref.watch(sportsRepositoryProvider);
  final result = await repo.getPopularSports();
  return result.fold(
    onSuccess: (data) => data,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

final recommendedSportsProvider =
    FutureProvider<List<SportEntity>>((ref) async {
  final repo = ref.watch(sportsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final preferredSports = user?.playerProfile?.preferredSports;

  final result =
      await repo.getRecommendedSports(userPreferredSports: preferredSports);
  return result.fold(
    onSuccess: (data) => data,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

final sportSearchQueryProvider = StateProvider<String>((ref) => '');

final selectedCategoryFilterProvider =
    StateProvider<SportCategory>((ref) => SportCategory.all);

final filteredSportsProvider = Provider<AsyncValue<List<SportEntity>>>((ref) {
  final allSportsAsync = ref.watch(allSportsProvider);
  final query = ref.watch(sportSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);

  return allSportsAsync.whenData((sports) {
    return sports.where((sport) {
      final matchesQuery = query.isEmpty ||
          sport.name.toLowerCase().contains(query) ||
          sport.description.toLowerCase().contains(query);

      final matchesCategory =
          category == SportCategory.all || sport.categories.contains(category);

      return matchesQuery && matchesCategory;
    }).toList();
  });
});

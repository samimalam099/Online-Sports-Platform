import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/sports_local_data_source.dart';
import '../../data/datasources/sports_remote_data_source.dart';
import '../../data/repositories/sports_repository_impl.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';
import '../../domain/repositories/sports_repository.dart';

final sportsRemoteDataSourceProvider = Provider<SportsRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SportsRemoteDataSourceImpl(apiClient);
});

final sportsLocalDataSourceProvider = Provider<SportsLocalDataSource>((ref) {
  return SportsLocalDataSourceImpl();
});

final sportsRepositoryProvider = Provider<SportsRepository>((ref) {
  final remoteDS = ref.watch(sportsRemoteDataSourceProvider);
  return SportsRepositoryImpl(remoteDataSource: remoteDS);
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

final userPreferredSportsProvider =
    StateNotifierProvider<UserPreferredSportsNotifier, List<String>>((ref) {
  final user = ref.watch(currentUserProvider);
  final initialList = user?.playerProfile?.preferredSports ??
      ['Cricket', 'Football', 'Badminton'];
  return UserPreferredSportsNotifier(initialList);
});

class UserPreferredSportsNotifier extends StateNotifier<List<String>> {
  UserPreferredSportsNotifier(super.initialState);

  void toggleSport(String sport) {
    if (state.contains(sport)) {
      if (state.length > 1) {
        state = state.where((s) => s != sport).toList();
      }
    } else {
      state = [...state, sport];
    }
  }

  void addSport(String sport) {
    if (!state.contains(sport)) {
      state = [...state, sport];
    }
  }

  void removeSport(String sport) {
    if (state.contains(sport) && state.length > 1) {
      state = state.where((s) => s != sport).toList();
    }
  }

  void setSports(List<String> sports) {
    if (sports.isNotEmpty) {
      state = sports;
    }
  }
}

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

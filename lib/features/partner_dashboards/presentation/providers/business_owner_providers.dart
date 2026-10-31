import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/academies/data/datasources/academy_remote_data_source.dart';
import '../../../../features/academies/data/models/academy_model.dart';
import '../../../../features/academies/presentation/providers/academy_providers.dart';
import '../../../../features/grounds/data/datasources/ground_remote_data_source.dart';
import '../../../../features/grounds/domain/entities/sports_venue.dart';
import '../../../../features/grounds/presentation/providers/ground_providers.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';

final myGroundsProvider = FutureProvider<List<SportsVenue>>((ref) async {
  final ds = ref.watch(groundRemoteDataSourceProvider);
  final user = ref.watch(currentUserProvider);
  return ds.fetchMyGrounds(ownerId: user?.id);
});

final myAcademiesProvider = FutureProvider<List<AcademyModel>>((ref) async {
  final ds = ref.watch(academyRemoteDataSourceProvider);
  return ds.fetchMyAcademies();
});

class MyGroundsNotifier extends StateNotifier<AsyncValue<List<SportsVenue>>> {
  final GroundRemoteDataSource _ds;
  final Ref _ref;

  MyGroundsNotifier(this._ds, this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      state = const AsyncValue.loading();
      final user = _ref.read(currentUserProvider);
      final grounds = await _ds.fetchMyGrounds(ownerId: user?.id);
      state = AsyncValue.data(grounds);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<SportsVenue> registerGround(Map<String, dynamic> data) async {
    final user = _ref.read(currentUserProvider);
    final currentUserId = user?.id ?? '';
    final payload = Map<String, dynamic>.from(data);
    if (currentUserId.isNotEmpty && !payload.containsKey('ownerId')) {
      payload['ownerId'] = currentUserId;
    }
    final result = await _ds.registerGround(payload);
    await refresh();
    return result;
  }
}

final myGroundsNotifierProvider = StateNotifierProvider<MyGroundsNotifier, AsyncValue<List<SportsVenue>>>((ref) {
  final ds = ref.watch(groundRemoteDataSourceProvider);
  return MyGroundsNotifier(ds, ref);
});

class MyAcademiesNotifier extends StateNotifier<AsyncValue<List<AcademyModel>>> {
  final AcademyRemoteDataSource _ds;

  MyAcademiesNotifier(this._ds) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      state = const AsyncValue.loading();
      final academies = await _ds.fetchMyAcademies();
      state = AsyncValue.data(academies);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<AcademyModel> createAcademy(Map<String, dynamic> data) async {
    final result = await _ds.createAcademy(data);
    await refresh();
    return result;
  }

  Future<AcademyModel> updateAcademy(String id, Map<String, dynamic> data) async {
    final result = await _ds.updateAcademy(id, data);
    await refresh();
    return result;
  }
}

final myAcademiesNotifierProvider = StateNotifierProvider<MyAcademiesNotifier, AsyncValue<List<AcademyModel>>>((ref) {
  final ds = ref.watch(academyRemoteDataSourceProvider);
  return MyAcademiesNotifier(ds);
});

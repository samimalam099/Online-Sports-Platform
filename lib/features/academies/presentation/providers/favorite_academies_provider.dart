import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/storage_service.dart';

class FavoriteAcademyNotifier extends StateNotifier<List<String>> {
  final StorageService _storageService;
  static const String _key = 'FAVORITE_ACADEMIES_LIST';

  FavoriteAcademyNotifier(this._storageService) : super([]) {
    _loadFavorites();
  }

  void _loadFavorites() {
    final raw = _storageService.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(raw);
        state = decoded.map((e) => e.toString()).toList();
      } catch (_) {
        state = [];
      }
    }
  }

  Future<void> toggleFavorite(String academyId) async {
    if (state.contains(academyId)) {
      state = state.where((id) => id != academyId).toList();
    } else {
      state = [...state, academyId];
    }
    await _storageService.setString(_key, jsonEncode(state));
  }

  bool isFavorite(String academyId) => state.contains(academyId);
}

final favoriteAcademiesProvider =
    StateNotifierProvider<FavoriteAcademyNotifier, List<String>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return FavoriteAcademyNotifier(storageService);
});

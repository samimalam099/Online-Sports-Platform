import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/storage_service.dart';

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  final StorageService _storageService;
  static const String _key = 'RECENT_SPORTS_SEARCHES';

  RecentSearchesNotifier(this._storageService) : super([]) {
    _loadRecent();
  }

  void _loadRecent() {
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

  Future<void> addSearch(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;

    final newList = [
      clean,
      ...state.where((item) => item.toLowerCase() != clean.toLowerCase())
    ];
    final cappedList = newList.take(10).toList();
    state = cappedList;
    await _storageService.setString(_key, jsonEncode(cappedList));
  }

  Future<void> removeSearch(String query) async {
    final newList = state
        .where((item) => item.toLowerCase() != query.toLowerCase())
        .toList();
    state = newList;
    await _storageService.setString(_key, jsonEncode(newList));
  }

  Future<void> clearAll() async {
    state = [];
    await _storageService.remove(_key);
  }
}

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return RecentSearchesNotifier(storageService);
});

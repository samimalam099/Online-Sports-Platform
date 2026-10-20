import '../models/sport_model.dart';

abstract class SportsLocalDataSource {
  Future<List<SportModel>> getAllSports();
  Future<List<SportModel>> getPopularSports();
  Future<List<SportModel>> searchSports(String query);
  Future<List<SportModel>> filterSports(String category);
  Future<SportModel?> getSportById(String id);
}

class SportsLocalDataSourceImpl implements SportsLocalDataSource {
  static const List<SportModel> _sportsList = [];

  @override
  Future<List<SportModel>> getAllSports() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _sportsList;
  }

  @override
  Future<List<SportModel>> getPopularSports() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _sportsList.where((s) => s.isPopular).toList();
  }

  @override
  Future<List<SportModel>> searchSports(String query) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _sportsList;
    return _sportsList.where((s) {
      return s.name.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<List<SportModel>> filterSports(String category) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (category.toUpperCase() == 'ALL') return _sportsList;
    return _sportsList
        .where((s) => s.categories.contains(category.toUpperCase()))
        .toList();
  }

  @override
  Future<SportModel?> getSportById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final normId = id.trim().toLowerCase().replaceAll('-', '_');
    try {
      return _sportsList.firstWhere(
        (s) => s.id == normId || s.slug == id.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}

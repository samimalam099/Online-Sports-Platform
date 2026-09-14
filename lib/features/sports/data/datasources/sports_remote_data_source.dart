import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/sport_model.dart';

abstract class SportsRemoteDataSource {
  Future<List<SportModel>> getAllSports({String? search});
  Future<List<SportModel>> getPopularSports();
  Future<List<SportModel>> searchSports(String query);
  Future<List<SportModel>> filterSports(String category);
  Future<SportModel?> getSportById(String id);
}

class SportsRemoteDataSourceImpl implements SportsRemoteDataSource {
  final ApiClient _apiClient;

  SportsRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  @override
  Future<List<SportModel>> getAllSports({String? search}) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': 100,
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final res = await _apiClient.get('/sports', queryParameters: queryParams);
      final rawList = _unwrapList(res);

      return rawList
          .whereType<Map>()
          .map((item) => SportModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<SportModel>> getPopularSports() async {
    final all = await getAllSports();
    return all.where((s) => s.isPopular || s.popularityScore > 0).toList();
  }

  @override
  Future<List<SportModel>> searchSports(String query) async {
    return getAllSports(search: query);
  }

  @override
  Future<List<SportModel>> filterSports(String category) async {
    final all = await getAllSports();
    if (category.toUpperCase() == 'ALL') return all;
    return all.where((s) => s.categories.map((c) => c.toUpperCase()).contains(category.toUpperCase())).toList();
  }

  @override
  Future<SportModel?> getSportById(String id) async {
    try {
      final res = await _apiClient.get('/sports/$id');
      final obj = _unwrapObject(res);
      if (obj == null) return null;
      return SportModel.fromJson(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }
}

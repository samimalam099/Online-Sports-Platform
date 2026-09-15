import '../models/sports_place_model.dart';

abstract class SportsPlaceLocalDataSource {
  Future<List<SportsPlaceModel>> getAllPlaces();
  Future<SportsPlaceModel?> getPlaceById(String id);
}

class SportsPlaceLocalDataSourceImpl implements SportsPlaceLocalDataSource {
  static const List<SportsPlaceModel> _places = [];

  @override
  Future<List<SportsPlaceModel>> getAllPlaces() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _places;
  }

  @override
  Future<SportsPlaceModel?> getPlaceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _places.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

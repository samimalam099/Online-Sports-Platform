import '../models/academy_model.dart';

abstract class AcademyLocalDataSource {
  Future<List<AcademyModel>> getAllAcademies();
  Future<AcademyModel?> getAcademyById(String id);
}

class AcademyLocalDataSourceImpl implements AcademyLocalDataSource {
  static const List<AcademyModel> _academies = [];

  @override
  Future<List<AcademyModel>> getAllAcademies() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _academies;
  }

  @override
  Future<AcademyModel?> getAcademyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _academies.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}

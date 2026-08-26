import '../../../../core/utils/result.dart';
import '../entities/academy_entity.dart';
import '../repositories/academy_repository.dart';

class GetAcademyByIdUseCase {
  final AcademyRepository _repository;

  GetAcademyByIdUseCase(this._repository);

  Future<Result<AcademyEntity?>> call(String id) {
    return _repository.getAcademyById(id);
  }
}

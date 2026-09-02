import '../../../../core/utils/result.dart';
import '../entities/academy_batch.dart';

abstract class AcademyBatchRepository {
  Future<Result<List<AcademyBatch>>> getBatchesForAcademy(
    String academyId, {
    String? sportId,
  });
  Future<Result<AcademyBatch?>> getBatchById(String batchId);
  Future<Result<AcademyBatch>> createBatch(AcademyBatch batch);
  Future<Result<AcademyBatch>> updateBatch(AcademyBatch batch);
}

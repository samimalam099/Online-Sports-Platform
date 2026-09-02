import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/repositories/academy_batch_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class AcademyBatchRepositoryImpl implements AcademyBatchRepository {
  final AcademyManagementLocalDataSource _dataSource;

  AcademyBatchRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AcademyBatch>>> getBatchesForAcademy(
    String academyId, {
    String? sportId,
  }) async {
    try {
      final batches =
          await _dataSource.getAcademyBatches(academyId, sportId: sportId);
      return Result.success(batches);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyBatch?>> getBatchById(String batchId) async {
    try {
      final batches = await _dataSource.getAcademyBatches('academy_101');
      try {
        return Result.success(batches.firstWhere((b) => b.id == batchId));
      } catch (_) {
        return Result.success(null);
      }
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyBatch>> createBatch(AcademyBatch batch) async {
    return Result.success(batch);
  }

  @override
  Future<Result<AcademyBatch>> updateBatch(AcademyBatch batch) async {
    return Result.success(batch);
  }
}

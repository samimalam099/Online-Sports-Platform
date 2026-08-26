import '../../domain/entities/verification_queue_item.dart';
import '../../domain/repositories/verification_repository.dart';
import '../datasources/admin_local_data_source.dart';

class VerificationRepositoryImpl implements VerificationRepository {
  final AdminLocalDataSource _dataSource;

  VerificationRepositoryImpl(this._dataSource);

  @override
  Future<List<VerificationQueueItem>> getVerificationQueue({
    String? entityType,
    VerificationQueueStatus? status,
  }) {
    return _dataSource.getVerificationQueue(
      entityType: entityType,
      status: status,
    );
  }

  @override
  Future<VerificationQueueItem> approveVerification({
    required String itemId,
    required String reviewedBy,
    String? reason,
  }) {
    return _dataSource.updateVerificationStatus(
      itemId: itemId,
      status: VerificationQueueStatus.approved,
      reviewedBy: reviewedBy,
      reason: reason,
    );
  }

  @override
  Future<VerificationQueueItem> rejectVerification({
    required String itemId,
    required String reviewedBy,
    required String reason,
  }) {
    return _dataSource.updateVerificationStatus(
      itemId: itemId,
      status: VerificationQueueStatus.rejected,
      reviewedBy: reviewedBy,
      reason: reason,
    );
  }

  @override
  Future<VerificationQueueItem> requestVerificationChanges({
    required String itemId,
    required String reviewedBy,
    required String reason,
  }) {
    return _dataSource.updateVerificationStatus(
      itemId: itemId,
      status: VerificationQueueStatus.changesRequested,
      reviewedBy: reviewedBy,
      reason: reason,
    );
  }
}

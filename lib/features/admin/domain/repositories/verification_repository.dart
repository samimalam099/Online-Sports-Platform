import '../entities/verification_queue_item.dart';

abstract class VerificationRepository {
  Future<List<VerificationQueueItem>> getVerificationQueue({
    String? entityType,
    VerificationQueueStatus? status,
  });

  Future<VerificationQueueItem> approveVerification({
    required String itemId,
    required String reviewedBy,
    String? reason,
  });

  Future<VerificationQueueItem> rejectVerification({
    required String itemId,
    required String reviewedBy,
    required String reason,
  });

  Future<VerificationQueueItem> requestVerificationChanges({
    required String itemId,
    required String reviewedBy,
    required String reason,
  });
}

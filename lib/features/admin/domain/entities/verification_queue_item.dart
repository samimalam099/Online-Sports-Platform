enum VerificationQueueStatus {
  pending,
  approved,
  rejected,
  changesRequested,
}

class VerificationQueueItem {
  final String id;
  final String entityType; // academy, coach, venue, seller, organizer
  final String entityId;
  final String entityName;
  final String verificationType;
  final VerificationQueueStatus status;
  final DateTime submittedAt;
  final int priority;
  final String? reviewReason;
  final String? reviewedBy;
  final Map<String, dynamic> metadata;

  const VerificationQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.entityName,
    required this.verificationType,
    this.status = VerificationQueueStatus.pending,
    required this.submittedAt,
    this.priority = 1,
    this.reviewReason,
    this.reviewedBy,
    this.metadata = const {},
  });

  VerificationQueueItem copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? entityName,
    String? verificationType,
    VerificationQueueStatus? status,
    DateTime? submittedAt,
    int? priority,
    String? reviewReason,
    String? reviewedBy,
    Map<String, dynamic>? metadata,
  }) {
    return VerificationQueueItem(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      entityName: entityName ?? this.entityName,
      verificationType: verificationType ?? this.verificationType,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      priority: priority ?? this.priority,
      reviewReason: reviewReason ?? this.reviewReason,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      metadata: metadata ?? this.metadata,
    );
  }
}

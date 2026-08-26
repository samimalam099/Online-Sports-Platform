enum ReportStatus {
  open,
  investigating,
  resolved,
  dismissed,
}

class PlatformReport {
  final String id;
  final String reporterId;
  final String
      targetType; // user, coach, academy, venue, tournament, seller, product, review
  final String targetId;
  final String category;
  final String description;
  final ReportStatus status;
  final int priority;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolutionNotes;

  const PlatformReport({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.category,
    required this.description,
    this.status = ReportStatus.open,
    this.priority = 1,
    this.assignedTo,
    required this.createdAt,
    this.resolvedAt,
    this.resolutionNotes,
  });

  PlatformReport copyWith({
    String? id,
    String? reporterId,
    String? targetType,
    String? targetId,
    String? category,
    String? description,
    ReportStatus? status,
    int? priority,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? resolvedAt,
    String? resolutionNotes,
  }) {
    return PlatformReport(
      id: id ?? this.id,
      reporterId: reporterId ?? this.reporterId,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      category: category ?? this.category,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
    );
  }
}

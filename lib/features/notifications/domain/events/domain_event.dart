class DomainEvent {
  final String id;
  final String type; // e.g. booking.created, match.score.updated, order.shipped
  final String aggregateType; // e.g. booking, match, order, video, ai
  final String aggregateId;
  final String? userId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int version;

  DomainEvent({
    required this.id,
    required this.type,
    required this.aggregateType,
    required this.aggregateId,
    this.userId,
    required this.payload,
    DateTime? createdAt,
    this.version = 1,
  }) : createdAt = createdAt ?? DateTime.now();
}

class DomainEventTypes {
  // Booking
  static const String bookingCreated = 'booking.created';
  static const String bookingConfirmed = 'booking.confirmed';
  static const String bookingCancelled = 'booking.cancelled';
  static const String bookingReminder = 'booking.reminder';
  static const String bookingExpiring = 'booking.expiring';

  // Academy & Membership
  static const String membershipActivated = 'membership.activated';
  static const String membershipExpiring = 'membership.expiring';
  static const String membershipExpired = 'membership.expired';
  static const String batchUpdated = 'batch.updated';
  static const String sessionReminder = 'session.reminder';
  static const String sessionCancelled = 'session.cancelled';

  // Coach
  static const String coachSessionConfirmed = 'coach.session.confirmed';
  static const String coachSessionReminder = 'coach.session.reminder';
  static const String coachSessionCancelled = 'coach.session.cancelled';
  static const String coachReviewReceived = 'coach.review.received';

  // Tournament
  static const String tournamentRegistrationConfirmed =
      'tournament.registration.confirmed';
  static const String tournamentRegistrationRejected =
      'tournament.registration.rejected';
  static const String tournamentFixturePublished =
      'tournament.fixture.published';
  static const String tournamentReminder = 'tournament.reminder';
  static const String tournamentCancelled = 'tournament.cancelled';

  // Match
  static const String matchStarting = 'match.starting';
  static const String matchLive = 'match.live';
  static const String matchScoreUpdated = 'match.score.updated';
  static const String matchResultPublished = 'match.result.published';
  static const String matchRescheduled = 'match.rescheduled';

  // Marketplace
  static const String orderConfirmed = 'order.confirmed';
  static const String orderShipped = 'order.shipped';
  static const String orderOutForDelivery = 'order.out_for_delivery';
  static const String orderDelivered = 'order.delivered';
  static const String returnApproved = 'return.approved';
  static const String refundCompleted = 'refund.completed';

  // Video Analysis
  static const String videoUploadCompleted = 'video.upload.completed';
  static const String videoAnalysisStarted = 'video.analysis.started';
  static const String videoAnalysisCompleted = 'video.analysis.completed';
  static const String videoAnalysisFailed = 'video.analysis.failed';
  static const String coachFeedbackReceived = 'coach.feedback.received';

  // AI Assistant
  static const String aiTaskCompleted = 'ai.task.completed';
  static const String aiTaskFailed = 'ai.task.failed';

  // System
  static const String securityAlert = 'security.alert';
  static const String systemMaintenance = 'system.maintenance';
}

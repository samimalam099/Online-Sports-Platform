enum BookingType {
  membership,
  extraSession,
}

enum BookingStatus {
  draft,
  pendingPayment,
  paymentProcessing,
  confirmed,
  pendingAcademyApproval,
  rejected,
  cancelled,
  expired,
}

enum PaymentStatus {
  initiated,
  pending,
  success,
  failed,
  cancelled,
  expired,
}

enum MembershipStatus {
  pending,
  active,
  paused,
  pendingApproval,
  expired,
  cancelled,
}

enum RefundStatus {
  none,
  requested,
  processing,
  refunded,
  rejected,
}

enum HoldStatus {
  active,
  converted,
  expired,
  cancelled,
}

class BookingHold {
  final String id;
  final String venueId;
  final String slotId;
  final String userId;
  final DateTime expiresAt;
  final HoldStatus status;

  const BookingHold({
    required this.id,
    required this.venueId,
    required this.slotId,
    required this.userId,
    required this.expiresAt,
    this.status = HoldStatus.active,
  });

  bool get isActive =>
      status == HoldStatus.active && DateTime.now().isBefore(expiresAt);
}

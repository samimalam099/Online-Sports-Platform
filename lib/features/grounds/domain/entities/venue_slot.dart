enum SlotStatus {
  available,
  held,
  booked,
  blocked,
  expired,
}

class VenueSlot {
  final String id;
  final String venueId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double price;
  final SlotStatus status;

  const VenueSlot({
    required this.id,
    required this.venueId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.status = SlotStatus.available,
  });

  bool get isBookable => status == SlotStatus.available;
}

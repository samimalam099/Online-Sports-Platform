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

  final String? bookedByName;
  final String? bookedByPhone;
  final String? notes;
  final bool isCheckedIn;

  const VenueSlot({
    required this.id,
    required this.venueId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.status = SlotStatus.available,
    this.bookedByName,
    this.bookedByPhone,
    this.notes,
    this.isCheckedIn = false,
  });

  bool get isBookable => status == SlotStatus.available;

  VenueSlot copyWith({
    String? id,
    String? venueId,
    DateTime? date,
    String? startTime,
    String? endTime,
    double? price,
    SlotStatus? status,
    String? bookedByName,
    String? bookedByPhone,
    String? notes,
    bool? isCheckedIn,
  }) {
    return VenueSlot(
      id: id ?? this.id,
      venueId: venueId ?? this.venueId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      price: price ?? this.price,
      status: status ?? this.status,
      bookedByName: bookedByName ?? this.bookedByName,
      bookedByPhone: bookedByPhone ?? this.bookedByPhone,
      notes: notes ?? this.notes,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }
}

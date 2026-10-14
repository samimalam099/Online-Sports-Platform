import 'ground_enums.dart';

class TimeSlot {
  final String id;
  final String resourceId;
  final String startTime; // e.g. "06:00"
  final String endTime; // e.g. "07:00"
  final SlotStatus status;
  final int priceInPaise;
  final bool isBooked;
  final bool isPast;

  const TimeSlot({
    required this.id,
    required this.resourceId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.priceInPaise,
    this.isBooked = false,
    this.isPast = false,
  });

  String get label => '$startTime – $endTime';

  TimeSlot copyWith({
    String? id,
    String? resourceId,
    String? startTime,
    String? endTime,
    SlotStatus? status,
    int? priceInPaise,
    bool? isBooked,
    bool? isPast,
  }) {
    return TimeSlot(
      id: id ?? this.id,
      resourceId: resourceId ?? this.resourceId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      priceInPaise: priceInPaise ?? this.priceInPaise,
      isBooked: isBooked ?? this.isBooked,
      isPast: isPast ?? this.isPast,
    );
  }
}

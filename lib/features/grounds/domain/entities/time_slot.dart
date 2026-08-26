import 'ground_enums.dart';

class TimeSlot {
  final String id;
  final String resourceId;
  final String startTime; // e.g. "06:00"
  final String endTime; // e.g. "07:00"
  final SlotStatus status;
  final int priceInPaise;

  const TimeSlot({
    required this.id,
    required this.resourceId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.priceInPaise,
  });

  String get label => '$startTime – $endTime';

  TimeSlot copyWith({SlotStatus? status}) {
    return TimeSlot(
      id: id,
      resourceId: resourceId,
      startTime: startTime,
      endTime: endTime,
      status: status ?? this.status,
      priceInPaise: priceInPaise,
    );
  }
}

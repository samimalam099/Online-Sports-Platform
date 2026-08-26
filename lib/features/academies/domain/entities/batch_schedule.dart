class BatchSchedule {
  final String id;
  final String batchId;
  final String dayOfWeek; // Monday, Tuesday, etc.
  final String startTime; // 06:00 AM
  final String endTime; // 07:30 AM
  final String? venueId;

  const BatchSchedule({
    required this.id,
    required this.batchId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.venueId,
  });
}

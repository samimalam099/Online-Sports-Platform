class VenueCancellationPolicy {
  final String id;
  final String venueId;
  final int minimumCancellationHours;
  final double refundPercentage;
  final bool allowCancellation;
  final bool allowReschedule;
  final String description;

  const VenueCancellationPolicy({
    required this.id,
    required this.venueId,
    required this.minimumCancellationHours,
    required this.refundPercentage,
    required this.allowCancellation,
    required this.allowReschedule,
    required this.description,
  });

  bool canCancel({required String dateStr, required String startTimeStr}) {
    if (!allowCancellation) return false;
    try {
      final parts = dateStr.split('-');
      final timeParts = startTimeStr.split(':');
      if (parts.length != 3 || timeParts.length != 2) return false;
      final slotStart = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
      final cutoff =
          slotStart.subtract(Duration(hours: minimumCancellationHours));
      return DateTime.now().isBefore(cutoff);
    } catch (_) {
      return false;
    }
  }
}

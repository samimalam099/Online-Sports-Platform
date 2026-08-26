class AcademyAnalytics {
  final int activeMembers;
  final int newMembersThisMonth;
  final double attendanceRate; // 0.0 to 1.0
  final int monthlyBookings;
  final double grossRevenue;
  final double retentionRate;

  const AcademyAnalytics({
    required this.activeMembers,
    required this.newMembersThisMonth,
    required this.attendanceRate,
    required this.monthlyBookings,
    required this.grossRevenue,
    required this.retentionRate,
  });
}

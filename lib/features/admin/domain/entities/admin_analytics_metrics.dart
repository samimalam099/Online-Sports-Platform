class AdminAnalyticsMetrics {
  final int totalUsers;
  final int activeUsers;
  final int newRegistrations;
  final int totalAcademies;
  final int totalCoaches;
  final int totalVenues;
  final int totalTournaments;
  final int totalOrders;
  final double totalRevenueInRupees;
  final int pendingVerifications;
  final int openReports;

  const AdminAnalyticsMetrics({
    required this.totalUsers,
    required this.activeUsers,
    required this.newRegistrations,
    required this.totalAcademies,
    required this.totalCoaches,
    required this.totalVenues,
    required this.totalTournaments,
    required this.totalOrders,
    required this.totalRevenueInRupees,
    required this.pendingVerifications,
    required this.openReports,
  });
}

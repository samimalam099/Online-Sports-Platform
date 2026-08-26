class TournamentAnnouncement {
  final String id;
  final String tournamentId;
  final String title;
  final String message;
  final DateTime createdAt;
  final String priority; // 'info', 'warning', 'urgent'

  const TournamentAnnouncement({
    required this.id,
    required this.tournamentId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.priority = 'info',
  });
}

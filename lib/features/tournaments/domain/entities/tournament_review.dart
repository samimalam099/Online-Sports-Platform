class TournamentReview {
  final String id;
  final String competitionId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerifiedParticipant;

  const TournamentReview({
    required this.id,
    required this.competitionId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerifiedParticipant = true,
  });
}

class CoachReview {
  final String id;
  final String coachId;
  final String userId;
  final String? academyId;
  final String? bookingId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerifiedBooking;
  final String status;
  final double coachingQuality;
  final double communication;
  final double knowledge;
  final double punctuality;
  final double value;

  const CoachReview({
    required this.id,
    required this.coachId,
    required this.userId,
    this.academyId,
    this.bookingId,
    this.userName = 'Verified Player',
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerifiedBooking = true,
    this.status = 'published',
    this.coachingQuality = 5.0,
    this.communication = 5.0,
    this.knowledge = 5.0,
    this.punctuality = 5.0,
    this.value = 5.0,
  });
}

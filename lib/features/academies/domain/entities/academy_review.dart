class AcademyReview {
  final String id;
  final String academyId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerifiedBooking;

  const AcademyReview({
    required this.id,
    required this.academyId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerifiedBooking = true,
  });
}

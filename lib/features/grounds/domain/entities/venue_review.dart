class VenueReview {
  final String id;
  final String venueId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerifiedBooking;

  const VenueReview({
    required this.id,
    required this.venueId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.isVerifiedBooking,
  });
}

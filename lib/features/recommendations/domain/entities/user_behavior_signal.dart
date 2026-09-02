enum BehaviorSignalType {
  academyViewed,
  academySaved,
  academyJoined,
  groundViewed,
  groundBooked,
  coachViewed,
  coachBooked,
  tournamentViewed,
  tournamentRegistered,
  matchViewed,
  matchFollowed,
  productViewed,
  productSearched,
  productAddedToWishlist,
  productAddedToCart,
  videoUploaded,
  videoAnalyzed,
  aiSearchPerformed;

  double get baseWeight {
    switch (this) {
      case BehaviorSignalType.academyViewed:
      case BehaviorSignalType.groundViewed:
      case BehaviorSignalType.coachViewed:
      case BehaviorSignalType.tournamentViewed:
      case BehaviorSignalType.matchViewed:
      case BehaviorSignalType.productViewed:
        return 1.0; // Low signal

      case BehaviorSignalType.productSearched:
      case BehaviorSignalType.aiSearchPerformed:
        return 2.0; // Medium signal

      case BehaviorSignalType.academySaved:
      case BehaviorSignalType.matchFollowed:
      case BehaviorSignalType.productAddedToWishlist:
      case BehaviorSignalType.productAddedToCart:
      case BehaviorSignalType.videoUploaded:
        return 3.5; // High signal

      case BehaviorSignalType.academyJoined:
      case BehaviorSignalType.groundBooked:
      case BehaviorSignalType.coachBooked:
      case BehaviorSignalType.tournamentRegistered:
      case BehaviorSignalType.videoAnalyzed:
        return 6.0; // Very high signal
    }
  }
}

class UserBehaviorSignal {
  final String id;
  final String userId;
  final BehaviorSignalType signalType;
  final String sportId;
  final String entityId;
  final Map<String, dynamic> metadata;
  final DateTime timestamp;

  const UserBehaviorSignal({
    required this.id,
    required this.userId,
    required this.signalType,
    required this.sportId,
    required this.entityId,
    this.metadata = const {},
    required this.timestamp,
  });
}

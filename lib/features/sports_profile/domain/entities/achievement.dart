enum AchievementRarity {
  common,
  uncommon,
  rare,
  epic,
  legendary;

  String get label {
    switch (this) {
      case AchievementRarity.common:
        return 'Common';
      case AchievementRarity.uncommon:
        return 'Uncommon';
      case AchievementRarity.rare:
        return 'Rare';
      case AchievementRarity.epic:
        return 'Epic';
      case AchievementRarity.legendary:
        return 'Legendary';
    }
  }
}

enum AchievementCategory {
  participation,
  winning,
  tournament,
  consistency,
  leadership,
  sportSpecific;

  String get label {
    switch (this) {
      case AchievementCategory.participation:
        return 'Participation';
      case AchievementCategory.winning:
        return 'Winning';
      case AchievementCategory.tournament:
        return 'Tournament';
      case AchievementCategory.consistency:
        return 'Consistency';
      case AchievementCategory.leadership:
        return 'Leadership';
      case AchievementCategory.sportSpecific:
        return 'Sport Specific';
    }
  }
}

enum VerificationStatus {
  unverified,
  pending,
  verified;

  String get label {
    switch (this) {
      case VerificationStatus.unverified:
        return 'Unverified';
      case VerificationStatus.pending:
        return 'Pending Verification';
      case VerificationStatus.verified:
        return '✓ Verified';
    }
  }
}

class Achievement {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String sportId;
  final String sportName;
  final String iconName;
  final AchievementRarity rarity;
  final AchievementCategory category;
  final VerificationStatus verificationStatus;
  final DateTime? earnedAt;
  final DateTime? claimedAt;
  final bool isClaimed;
  final bool isLocked;
  final int currentProgress;
  final int targetProgress;
  final String progressUnit;
  final String? uniqueReferenceId;
  final String? matchOrTournamentName;
  final String? relevantStats;

  const Achievement({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.sportId,
    required this.sportName,
    required this.iconName,
    required this.rarity,
    required this.category,
    this.verificationStatus = VerificationStatus.verified,
    this.earnedAt,
    this.claimedAt,
    this.isClaimed = false,
    this.isLocked = false,
    this.currentProgress = 0,
    this.targetProgress = 1,
    this.progressUnit = '',
    this.uniqueReferenceId,
    this.matchOrTournamentName,
    this.relevantStats,
  });

  double get progressPercentage {
    if (targetProgress <= 0) return 1.0;
    return (currentProgress / targetProgress).clamp(0.0, 1.0);
  }

  Achievement copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? sportId,
    String? sportName,
    String? iconName,
    AchievementRarity? rarity,
    AchievementCategory? category,
    VerificationStatus? verificationStatus,
    DateTime? earnedAt,
    DateTime? claimedAt,
    bool? isClaimed,
    bool? isLocked,
    int? currentProgress,
    int? targetProgress,
    String? progressUnit,
    String? uniqueReferenceId,
    String? matchOrTournamentName,
    String? relevantStats,
  }) {
    return Achievement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      sportId: sportId ?? this.sportId,
      sportName: sportName ?? this.sportName,
      iconName: iconName ?? this.iconName,
      rarity: rarity ?? this.rarity,
      category: category ?? this.category,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      earnedAt: earnedAt ?? this.earnedAt,
      claimedAt: claimedAt ?? this.claimedAt,
      isClaimed: isClaimed ?? this.isClaimed,
      isLocked: isLocked ?? this.isLocked,
      currentProgress: currentProgress ?? this.currentProgress,
      targetProgress: targetProgress ?? this.targetProgress,
      progressUnit: progressUnit ?? this.progressUnit,
      uniqueReferenceId: uniqueReferenceId ?? this.uniqueReferenceId,
      matchOrTournamentName:
          matchOrTournamentName ?? this.matchOrTournamentName,
      relevantStats: relevantStats ?? this.relevantStats,
    );
  }
}

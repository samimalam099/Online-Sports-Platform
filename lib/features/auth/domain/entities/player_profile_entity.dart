enum SkillLevel {
  beginner,
  intermediate,
  advanced,
  professional,
}

extension SkillLevelX on SkillLevel {
  String get displayName {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.advanced:
        return 'Advanced';
      case SkillLevel.professional:
        return 'Professional';
    }
  }

  static SkillLevel fromString(String val) {
    switch (val.toLowerCase()) {
      case 'beginner':
        return SkillLevel.beginner;
      case 'intermediate':
        return SkillLevel.intermediate;
      case 'advanced':
        return SkillLevel.advanced;
      case 'professional':
        return SkillLevel.professional;
      default:
        return SkillLevel.beginner;
    }
  }
}

class PlayerProfileEntity {
  final String playerId;
  final String name;
  final String? profilePhoto;
  final String city;
  final String state;
  final List<String> preferredSports;
  final String? primaryPosition;
  final SkillLevel skillLevel;
  final DateTime joinedDate;

  const PlayerProfileEntity({
    required this.playerId,
    required this.name,
    this.profilePhoto,
    required this.city,
    required this.state,
    required this.preferredSports,
    this.primaryPosition,
    required this.skillLevel,
    required this.joinedDate,
  });

  PlayerProfileEntity copyWith({
    String? playerId,
    String? name,
    String? profilePhoto,
    String? city,
    String? state,
    List<String>? preferredSports,
    String? primaryPosition,
    SkillLevel? skillLevel,
    DateTime? joinedDate,
  }) {
    return PlayerProfileEntity(
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      city: city ?? this.city,
      state: state ?? this.state,
      preferredSports: preferredSports ?? this.preferredSports,
      primaryPosition: primaryPosition ?? this.primaryPosition,
      skillLevel: skillLevel ?? this.skillLevel,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}

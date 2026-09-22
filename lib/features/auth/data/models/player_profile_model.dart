import '../../domain/entities/player_profile_entity.dart';

class PlayerProfileModel {
  final String playerId;
  final String name;
  final String? profilePhoto;
  final String city;
  final String state;
  final List<String> preferredSports;
  final String? primaryPosition;
  final String skillLevel;
  final String joinedDate;

  const PlayerProfileModel({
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

  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) {
    return PlayerProfileModel(
      playerId: (json['playerId'] ?? json['id'] ?? json['userId'])?.toString() ?? '',
      name: (json['name'] as String?) ?? '',
      profilePhoto: (json['profilePhoto'] ?? json['profileImage']) as String?,
      city: json['city'] as String? ?? 'Mumbai',
      state: json['state'] as String? ?? 'Maharashtra',
      preferredSports: (json['preferredSports'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['preferredSport'] != null ? [json['preferredSport'].toString()] : []),
      primaryPosition: (json['primaryPosition'] ?? json['position'] ?? json['role']) as String?,
      skillLevel: json['skillLevel'] as String? ?? 'beginner',
      joinedDate:
          (json['joinedDate'] ?? json['createdAt']) as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'name': name,
      'profilePhoto': profilePhoto,
      'city': city,
      'state': state,
      'preferredSports': preferredSports,
      'primaryPosition': primaryPosition,
      'skillLevel': skillLevel,
      'joinedDate': joinedDate,
    };
  }

  PlayerProfileEntity toEntity() {
    return PlayerProfileEntity(
      playerId: playerId,
      name: name,
      profilePhoto: profilePhoto,
      city: city,
      state: state,
      preferredSports: preferredSports,
      primaryPosition: primaryPosition,
      skillLevel: SkillLevelX.fromString(skillLevel),
      joinedDate: DateTime.tryParse(joinedDate) ?? DateTime.now(),
    );
  }

  factory PlayerProfileModel.fromEntity(PlayerProfileEntity entity) {
    return PlayerProfileModel(
      playerId: entity.playerId,
      name: entity.name,
      profilePhoto: entity.profilePhoto,
      city: entity.city,
      state: entity.state,
      preferredSports: entity.preferredSports,
      primaryPosition: entity.primaryPosition,
      skillLevel: entity.skillLevel.name,
      joinedDate: entity.joinedDate.toIso8601String(),
    );
  }
}

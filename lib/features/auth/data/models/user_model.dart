import '../../domain/entities/user_entity.dart';
import '../../domain/entities/user_role.dart';
import 'player_profile_model.dart';

class UserModel {
  final String id;
  final String name;
  final String? email;
  final String phone;
  final String? profileImage;
  final String? city;
  final String? state;
  final List<String> roles;
  final String activeRole;
  final bool isProfileCompleted;
  final bool isVerified;
  final bool onboardingCompleted;
  final List<String> preferredSports;
  final String createdAt;
  final String updatedAt;
  final PlayerProfileModel? playerProfile;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.phone,
    this.profileImage,
    this.city,
    this.state,
    required this.roles,
    required this.activeRole,
    required this.isProfileCompleted,
    required this.isVerified,
    this.onboardingCompleted = false,
    this.preferredSports = const [],
    required this.createdAt,
    required this.updatedAt,
    this.playerProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final List<String> parsedRoles = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList()
        : (json['role'] != null ? [json['role'].toString()] : ['PLAYER']);

    final activeRole = json['activeRole'] as String? ?? (json['role'] as String?) ?? 'PLAYER';

    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
      phone: (json['phone'] ?? json['mobile']) as String? ?? '',
      profileImage: json['profileImage'] as String?,
      city: (json['city'] ?? json['playerProfile']?['city'] ?? json['organizerProfile']?['city'] ?? json['coachProfile']?['city']) as String?,
      state: (json['state'] ?? json['playerProfile']?['state'] ?? json['organizerProfile']?['state'] ?? json['coachProfile']?['state']) as String?,
      roles: parsedRoles,
      activeRole: activeRole,
      isProfileCompleted: json['isProfileCompleted'] as bool? ?? true,
      isVerified: json['isVerified'] as bool? ?? false,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      preferredSports: json['preferredSports'] is List
          ? (json['preferredSports'] as List).map((e) => e.toString()).toList()
          : (json['playerProfile']?['preferredSport'] != null
              ? [json['playerProfile']['preferredSport'].toString()]
              : []),
      createdAt:
          json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      updatedAt:
          json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
      playerProfile: json['playerProfile'] is Map
          ? PlayerProfileModel.fromJson(
              Map<String, dynamic>.from(json['playerProfile'] as Map))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'city': city,
      'state': state,
      'roles': roles,
      'activeRole': activeRole,
      'isProfileCompleted': isProfileCompleted,
      'isVerified': isVerified,
      'onboardingCompleted': onboardingCompleted,
      'preferredSports': preferredSports,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'playerProfile': playerProfile?.toJson(),
    };
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      phone: phone,
      profileImage: profileImage,
      city: city,
      state: state,
      roles: roles.map((r) => UserRoleX.fromString(r)).toList(),
      activeRole: UserRoleX.fromString(activeRole),
      isProfileCompleted: isProfileCompleted,
      isVerified: isVerified,
      onboardingCompleted: onboardingCompleted,
      preferredSports: preferredSports,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
      playerProfile: playerProfile?.toEntity(),
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      phone: entity.phone,
      profileImage: entity.profileImage,
      city: entity.city,
      state: entity.state,
      roles: entity.roles.map((r) => r.value).toList(),
      activeRole: entity.activeRole.value,
      isProfileCompleted: entity.isProfileCompleted,
      isVerified: entity.isVerified,
      onboardingCompleted: entity.onboardingCompleted,
      preferredSports: entity.preferredSports,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      playerProfile: entity.playerProfile != null
          ? PlayerProfileModel.fromEntity(entity.playerProfile!)
          : null,
    );
  }
}

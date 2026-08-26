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
    required this.createdAt,
    required this.updatedAt,
    this.playerProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String? ?? '',
      profileImage: json['profileImage'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['PLAYER'],
      activeRole: json['activeRole'] as String? ?? 'PLAYER',
      isProfileCompleted: json['isProfileCompleted'] as bool? ?? false,
      isVerified: json['isVerified'] as bool? ?? false,
      createdAt:
          json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      updatedAt:
          json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
      playerProfile: json['playerProfile'] != null
          ? PlayerProfileModel.fromJson(
              json['playerProfile'] as Map<String, dynamic>)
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
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      playerProfile: entity.playerProfile != null
          ? PlayerProfileModel.fromEntity(entity.playerProfile!)
          : null,
    );
  }
}

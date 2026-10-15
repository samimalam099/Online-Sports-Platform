import 'player_profile_entity.dart';
import 'user_role.dart';

class UserEntity {
  final String id;
  final String name;
  final String? email;
  final String phone;
  final String? profileImage;
  final String? city;
  final String? state;
  final List<UserRole> roles;
  final UserRole activeRole;
  final bool isProfileCompleted;
  final bool isVerified;
  final bool onboardingCompleted;
  final List<String> preferredSports;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PlayerProfileEntity? playerProfile;

  String? get profileImageUrl => profileImage;

  const UserEntity({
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

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? city,
    String? state,
    List<UserRole>? roles,
    UserRole? activeRole,
    bool? isProfileCompleted,
    bool? isVerified,
    bool? onboardingCompleted,
    List<String>? preferredSports,
    DateTime? createdAt,
    DateTime? updatedAt,
    PlayerProfileEntity? playerProfile,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      city: city ?? this.city,
      state: state ?? this.state,
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      isProfileCompleted: isProfileCompleted ?? this.isProfileCompleted,
      isVerified: isVerified ?? this.isVerified,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      preferredSports: preferredSports ?? this.preferredSports,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      playerProfile: playerProfile ?? this.playerProfile,
    );
  }
}

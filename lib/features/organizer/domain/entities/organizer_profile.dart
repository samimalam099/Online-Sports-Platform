import '../../../auth/domain/entities/user_role.dart';

class OrganizerProfile {
  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String organizationName;
  final String city;
  final String? state;
  final String? description;
  final String? profilePhotoUrl;
  final bool isVerified;
  final UserRole role;
  final String? token;
  final DateTime createdAt;

  const OrganizerProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.organizationName,
    required this.city,
    this.state,
    this.description,
    this.profilePhotoUrl,
    this.isVerified = true,
    this.role = UserRole.organizer,
    this.token,
    required this.createdAt,
  });

  OrganizerProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? mobileNumber,
    String? organizationName,
    String? city,
    String? state,
    String? description,
    String? profilePhotoUrl,
    bool? isVerified,
    UserRole? role,
    String? token,
    DateTime? createdAt,
  }) {
    return OrganizerProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      organizationName: organizationName ?? this.organizationName,
      city: city ?? this.city,
      state: state ?? this.state,
      description: description ?? this.description,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      isVerified: isVerified ?? this.isVerified,
      role: role ?? this.role,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'mobileNumber': mobileNumber,
      'organizationName': organizationName,
      'city': city,
      'state': state,
      'description': description,
      'profilePhotoUrl': profilePhotoUrl,
      'isVerified': isVerified,
      'role': role.value,
      'token': token,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrganizerProfile.fromJson(Map<String, dynamic> json) {
    return OrganizerProfile(
      id: json['id'] as String? ?? 'org_${DateTime.now().millisecondsSinceEpoch}',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobileNumber: json['mobileNumber'] as String? ?? '',
      organizationName: json['organizationName'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String?,
      description: json['description'] as String?,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? true,
      role: UserRoleX.fromString(json['role'] as String? ?? 'ORGANIZER'),
      token: json['token'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

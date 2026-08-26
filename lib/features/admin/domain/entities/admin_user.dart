import 'rbac_models.dart';

enum AccountStatus {
  active,
  suspended,
  deactivated,
}

class AdminUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final AccountStatus status;
  final List<Role> roles;
  final DateTime registeredAt;
  final DateTime lastLoginAt;

  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.status = AccountStatus.active,
    this.roles = const [],
    required this.registeredAt,
    required this.lastLoginAt,
  });

  bool hasPermission(String permission) {
    return roles.any((role) => role.hasPermission(permission));
  }

  AdminUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    AccountStatus? status,
    List<Role>? roles,
    DateTime? registeredAt,
    DateTime? lastLoginAt,
  }) {
    return AdminUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      roles: roles ?? this.roles,
      registeredAt: registeredAt ?? this.registeredAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}

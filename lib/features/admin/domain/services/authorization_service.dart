import '../entities/admin_user.dart';

class AuthorizationService {
  bool hasPermission(AdminUser? user, String permission) {
    if (user == null) return false;
    return user.hasPermission(permission);
  }

  bool hasAnyPermission(AdminUser? user, List<String> permissions) {
    if (user == null) return false;
    return permissions.any((p) => user.hasPermission(p));
  }

  bool hasAllPermissions(AdminUser? user, List<String> permissions) {
    if (user == null) return false;
    return permissions.every((p) => user.hasPermission(p));
  }
}

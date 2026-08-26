import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/domain/entities/admin_user.dart';
import 'package:sports_platform/features/admin/domain/entities/rbac_models.dart';
import 'package:sports_platform/features/admin/domain/services/authorization_service.dart';

void main() {
  group('RBAC & AuthorizationService Tests', () {
    late AuthorizationService authService;

    setUp(() {
      authService = AuthorizationService();
    });

    test('SuperAdmin possesses all permissions', () {
      const superAdminRole = Role(
        id: 'r_superadmin',
        name: 'SuperAdmin',
        description: 'SuperAdmin role',
        permissions: Permission.allPermissions,
      );

      final user = AdminUser(
        id: 'usr_super',
        name: 'Super User',
        email: 'super@admin.com',
        phone: '1234567890',
        roles: [superAdminRole],
        registeredAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      expect(authService.hasPermission(user, Permission.usersRead), isTrue);
      expect(
          authService.hasPermission(user, Permission.academiesVerify), isTrue);
      expect(authService.hasPermission(user, Permission.auditRead), isTrue);
      expect(
          authService.hasAllPermissions(
              user, [Permission.usersRead, Permission.auditRead]),
          isTrue);
    });

    test(
        'Moderator possesses limited permissions and fails unauthorized checks',
        () {
      const moderatorRole = Role(
        id: 'r_mod',
        name: 'Moderator',
        description: 'Moderator role',
        permissions: [Permission.usersRead, Permission.reviewsModerate],
      );

      final user = AdminUser(
        id: 'usr_mod',
        name: 'Moderator User',
        email: 'mod@admin.com',
        phone: '1234567891',
        roles: [moderatorRole],
        registeredAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      expect(authService.hasPermission(user, Permission.usersRead), isTrue);
      expect(
          authService.hasPermission(user, Permission.reviewsModerate), isTrue);
      expect(authService.hasPermission(user, Permission.auditRead), isFalse);
    });
  });
}

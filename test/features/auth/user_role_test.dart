import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/auth/domain/entities/user_role.dart';

void main() {
  group('UserRole Enum & Extension Tests', () {
    test('UserRole serialization and deserialization works correctly', () {
      expect(UserRole.player.value, equals('PLAYER'));
      expect(UserRole.coach.value, equals('COACH'));
      expect(UserRole.academyOwner.value, equals('ACADEMY_OWNER'));
      expect(UserRole.groundOwner.value, equals('GROUND_OWNER'));

      expect(UserRoleX.fromString('PLAYER'), equals(UserRole.player));
      expect(UserRoleX.fromString('COACH'), equals(UserRole.coach));
      expect(
          UserRoleX.fromString('ACADEMY_OWNER'), equals(UserRole.academyOwner));
      expect(
          UserRoleX.fromString('GROUND_OWNER'), equals(UserRole.groundOwner));
      expect(UserRoleX.fromString('ORGANIZER'), equals(UserRole.organizer));
      expect(UserRoleX.fromString('SELLER'), equals(UserRole.seller));
    });

    test('UserRole provides user-friendly display names', () {
      expect(UserRole.player.displayName, equals('Player'));
      expect(UserRole.coach.displayName, equals('Coach'));
      expect(UserRole.academyOwner.displayName, equals('Academy Owner'));
      expect(UserRole.groundOwner.displayName, equals('Ground Owner'));
    });
  });
}

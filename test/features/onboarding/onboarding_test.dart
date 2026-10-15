import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/auth/data/models/user_model.dart';
import 'package:sports_platform/features/auth/domain/entities/user_entity.dart';
import 'package:sports_platform/features/auth/domain/entities/user_role.dart';

void main() {
  group('Onboarding Entity and Model Tests', () {
    test('UserModel serializes and deserializes onboardingCompleted and preferredSports', () {
      final json = {
        'id': 'u1',
        'name': 'Test User',
        'email': 'test@example.com',
        'phone': '9876543210',
        'roles': ['PLAYER'],
        'activeRole': 'PLAYER',
        'isProfileCompleted': true,
        'isVerified': true,
        'onboardingCompleted': true,
        'preferredSports': ['Cricket', 'Tennis'],
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      final model = UserModel.fromJson(json);
      expect(model.onboardingCompleted, isTrue);
      expect(model.preferredSports, containsAll(['Cricket', 'Tennis']));

      final serialized = model.toJson();
      expect(serialized['onboardingCompleted'], isTrue);
      expect(serialized['preferredSports'], containsAll(['Cricket', 'Tennis']));

      final entity = model.toEntity();
      expect(entity.onboardingCompleted, isTrue);
      expect(entity.preferredSports, containsAll(['Cricket', 'Tennis']));
    });

    test('UserEntity defaults onboardingCompleted to false and handles copyWith', () {
      final user = UserEntity(
        id: 'u2',
        name: 'Guest Player',
        phone: '9999999999',
        roles: const [UserRole.player],
        activeRole: UserRole.player,
        isProfileCompleted: true,
        isVerified: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.onboardingCompleted, isFalse);
      expect(user.preferredSports, isEmpty);

      final updated = user.copyWith(
        onboardingCompleted: true,
        preferredSports: ['Football'],
      );

      expect(updated.onboardingCompleted, isTrue);
      expect(updated.preferredSports, equals(['Football']));
      expect(updated.name, equals('Guest Player'));
    });
  });
}

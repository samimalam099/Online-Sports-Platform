import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/errors/failure.dart';
import 'package:sports_platform/core/utils/result.dart';
import 'package:sports_platform/features/auth/domain/entities/user_entity.dart';
import 'package:sports_platform/features/auth/domain/entities/user_role.dart';
import 'package:sports_platform/features/auth/domain/repositories/auth_repository.dart';
import 'package:sports_platform/features/auth/presentation/providers/auth_notifier.dart';
import 'package:sports_platform/features/auth/presentation/providers/auth_state.dart';

class MockAuthRepository implements AuthRepository {
  UserEntity? _currentUser;
  bool _isAuthenticated = false;

  @override
  Future<Result<UserEntity>> loginWithEmail({required String email, required String password}) async {
    _isAuthenticated = true;
    _currentUser = UserEntity(
      id: 'usr_test_1',
      name: 'Test User',
      email: email,
      phone: '+919876543210',
      roles: const [UserRole.player],
      activeRole: UserRole.player,
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<UserEntity>> loginWithGoogle({
    required String email,
    String? idToken,
    String? name,
    String? photoUrl,
  }) async {
    _isAuthenticated = true;
    _currentUser = UserEntity(
      id: 'usr_google_1',
      name: name ?? 'Google User',
      email: email,
      phone: '+919876543210',
      roles: const [UserRole.player],
      activeRole: UserRole.player,
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<UserEntity>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    required String city,
    required String state,
    String? organizationName,
    String? specialization,
  }) async {
    _isAuthenticated = true;
    _currentUser = UserEntity(
      id: 'usr_test_1',
      name: name,
      email: email,
      phone: phone,
      city: city,
      state: state,
      roles: const [UserRole.player],
      activeRole: UserRole.player,
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<void>> sendOtp(String phone) async {
    return Result.success(null);
  }

  @override
  Future<Result<UserEntity>> verifyOtp(
      {required String phone, required String otp}) async {
    _isAuthenticated = true;
    _currentUser = UserEntity(
      id: 'usr_test_1',
      name: '',
      phone: phone,
      roles: const [UserRole.player],
      activeRole: UserRole.player,
      isProfileCompleted: false,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<UserEntity>> completeProfile({
    required String name,
    required String city,
    required String state,
    required List<UserRole> roles,
    List<String>? preferredSports,
  }) async {
    _currentUser = UserEntity(
      id: _currentUser?.id ?? 'usr_test_1',
      name: name,
      phone: _currentUser?.phone ?? '+919876543210',
      city: city,
      state: state,
      roles: roles,
      activeRole: roles.first,
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    return Result.success(_currentUser);
  }

  @override
  Future<Result<UserEntity>> switchActiveRole(UserRole newRole) async {
    if (_currentUser == null) {
      return Result.failure(const UIErrorFailure(message: 'No user session'));
    }
    _currentUser = _currentUser!.copyWith(activeRole: newRole);
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<void>> signOut() async {
    _currentUser = null;
    _isAuthenticated = false;
    return Result.success(null);
  }

  @override
  Future<bool> isAuthenticated() async {
    return _isAuthenticated;
  }

  @override
  Future<Result<UserEntity>> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  }) async {
    if (_currentUser == null) {
      return Result.failure(const UIErrorFailure(message: 'No user session'));
    }
    return Result.success(_currentUser!);
  }

  @override
  Future<Result<void>> updateOnboarding({
    bool? onboardingCompleted,
    List<String>? preferredSports,
  }) async {
    return Result.success(null);
  }

  @override
  Future<Result<Map<String, dynamic>>> getOnboardingStatus() async {
    return Result.success({
      'onboardingCompleted': true,
      'preferredSports': <String>['Cricket'],
    });
  }
}

void main() {
  late MockAuthRepository mockRepository;
  late AuthNotifier authNotifier;

  setUp(() {
    mockRepository = MockAuthRepository();
    authNotifier = AuthNotifier(mockRepository);
  });

  group('AuthNotifier Tests', () {
    test(
        'Initial state transitions from AuthInitial to Unauthenticated when no cached user',
        () async {
      await authNotifier.checkAuthStatus();
      expect(authNotifier.state, isA<Unauthenticated>());
    });

    test('sendOtp updates state to ProfileIncomplete', () async {
      final success = await authNotifier.sendOtp('9876543210');
      expect(success, isTrue);
      expect(authNotifier.state, isA<ProfileIncomplete>());
      final profileState = authNotifier.state as ProfileIncomplete;
      expect(profileState.user.phone, equals('9876543210'));
    });

    test('verifyOtp updates state to ProfileIncomplete for new user', () async {
      final success =
          await authNotifier.verifyOtp(phone: '9876543210', otp: '123456');
      expect(success, isTrue);
      expect(authNotifier.state, isA<ProfileIncomplete>());
    });

    test('completeProfile updates state to Authenticated with selected roles',
        () async {
      await authNotifier.verifyOtp(phone: '9876543210', otp: '123456');
      final success = await authNotifier.completeProfile(
        name: 'Rahul Sharma',
        city: 'Bengaluru',
        stateName: 'Karnataka',
        roles: [UserRole.player, UserRole.coach],
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<Authenticated>());
      final authState = authNotifier.state as Authenticated;
      expect(authState.user.name, equals('Rahul Sharma'));
      expect(
          authState.user.roles, containsAll([UserRole.player, UserRole.coach]));
      expect(authState.activeRole, equals(UserRole.player));
    });

    test('switchActiveRole updates active role context', () async {
      await authNotifier.verifyOtp(phone: '9876543210', otp: '123456');
      await authNotifier.completeProfile(
        name: 'Rahul Sharma',
        city: 'Bengaluru',
        stateName: 'Karnataka',
        roles: [UserRole.player, UserRole.coach],
      );

      await authNotifier.switchActiveRole(UserRole.coach);
      final authState = authNotifier.state as Authenticated;
      expect(authState.activeRole, equals(UserRole.coach));
    });

    test('signOut resets state to Unauthenticated', () async {
      await authNotifier.verifyOtp(phone: '9876543210', otp: '123456');
      await authNotifier.signOut();
      expect(authNotifier.state, isA<Unauthenticated>());
    });
  });
}

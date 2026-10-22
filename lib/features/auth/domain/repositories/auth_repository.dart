import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';
import '../entities/user_role.dart';

abstract class AuthRepository {
  Future<Result<UserEntity>> loginWithEmail({required String email, required String password});
  Future<Result<UserEntity>> loginWithGoogle({
    required String email,
    String? name,
    String? idToken,
    String? photoUrl,
  });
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
  });
  Future<Result<void>> sendOtp(String phone);
  Future<Result<UserEntity>> verifyOtp(
      {required String phone, required String otp});
  Future<Result<UserEntity>> completeProfile({
    required String name,
    required String city,
    required String state,
    required List<UserRole> roles,
    List<String>? preferredSports,
  });
  Future<Result<UserEntity>> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  });
  Future<Result<UserEntity?>> getCurrentUser();
  Future<Result<UserEntity>> switchActiveRole(UserRole newRole);
  Future<Result<void>> signOut();
  Future<bool> isAuthenticated();
  Future<Result<void>> updateOnboarding({
    bool? onboardingCompleted,
    List<String>? preferredSports,
  });
  Future<Result<Map<String, dynamic>>> getOnboardingStatus();
}

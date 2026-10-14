import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<Result<UserEntity>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _remoteDataSource.loginWithEmail(email: email, password: password);
      final accessToken = res['accessToken'] as String;
      final refreshToken = res['refreshToken'] as String;
      final userModel = res['user'] as UserModel;

      await _localDataSource.saveAccessToken(accessToken);
      await _localDataSource.saveRefreshToken(refreshToken);
      await _localDataSource.cacheUser(userModel);

      return Result.success(userModel.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
        UIErrorFailure(message: e.toString().contains('Invalid') ? e.toString().replaceAll('Exception: ', '') : 'Invalid email address or password. Access denied.'),
      );
    }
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
    try {
      final res = await _remoteDataSource.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
        city: city,
        state: state,
        organizationName: organizationName,
        specialization: specialization,
      );
      final accessToken = res['accessToken'] as String;
      final refreshToken = res['refreshToken'] as String;
      final userModel = res['user'] as UserModel;

      await _localDataSource.saveAccessToken(accessToken);
      await _localDataSource.saveRefreshToken(refreshToken);
      await _localDataSource.cacheUser(userModel);

      return Result.success(userModel.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
        UIErrorFailure(message: e.toString().contains('Exception:') ? e.toString().replaceAll('Exception: ', '') : e.toString()),
      );
    }
  }
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<Result<void>> sendOtp(String phone) async {
    try {
      await _remoteDataSource.sendOtp(phone);
      return Result.success(null);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to send OTP: ${e.toString()}'));
    }
  }

  @override
  Future<Result<UserEntity>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final res = await _remoteDataSource.verifyOtp(phone: phone, otp: otp);
      final accessToken = res['accessToken'] as String;
      final refreshToken = res['refreshToken'] as String;
      final userModel = res['user'] as UserModel;

      await _localDataSource.saveAccessToken(accessToken);
      await _localDataSource.saveRefreshToken(refreshToken);
      await _localDataSource.cacheUser(userModel);

      return Result.success(userModel.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'OTP verification failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<UserEntity>> completeProfile({
    required String name,
    required String city,
    required String state,
    required List<UserRole> roles,
    List<String>? preferredSports,
  }) async {
    try {
      final cachedUser = await _localDataSource.getCachedUser();
      if (cachedUser == null || cachedUser.id.isEmpty) {
        return Result.failure(
            const UIErrorFailure(message: 'Session expired. Please log in again.'));
      }
      final userId = cachedUser.id;

      final updatedModel = await _remoteDataSource.completeProfile(
        userId: userId,
        name: name,
        city: city,
        state: state,
        roles: roles,
        preferredSports: preferredSports,
      );

      await _localDataSource.cacheUser(updatedModel);
      return Result.success(updatedModel.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to complete profile: ${e.toString()}'));
    }
  }

  @override
  Future<Result<UserEntity>> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  }) async {
    try {
      final updatedModel = await _remoteDataSource.updateSportProfile(
        preferredSport: preferredSport,
        primaryPosition: primaryPosition,
      );

      await _localDataSource.cacheUser(updatedModel);
      return Result.success(updatedModel.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to update sport profile: ${e.toString()}'));
    }
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      final token = await _localDataSource.getAccessToken();
      if (token == null || token.isEmpty) {
        await _localDataSource.clearUser();
        return Result.success(null);
      }
      final cachedUser = await _localDataSource.getCachedUser();
      if (cachedUser == null) {
        return Result.success(null);
      }
      return Result.success(cachedUser.toEntity());
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to retrieve session: ${e.toString()}'));
    }
  }

  @override
  Future<Result<UserEntity>> switchActiveRole(UserRole newRole) async {
    try {
      final cached = await _localDataSource.getCachedUser();
      if (cached == null) {
        return Result.failure(
            const UIErrorFailure(message: 'No active user session found.'));
      }

      final updatedModel = UserModel(
        id: cached.id,
        name: cached.name,
        email: cached.email,
        phone: cached.phone,
        profileImage: cached.profileImage,
        city: cached.city,
        state: cached.state,
        roles: cached.roles,
        activeRole: newRole.value,
        isProfileCompleted: cached.isProfileCompleted,
        isVerified: cached.isVerified,
        createdAt: cached.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        playerProfile: cached.playerProfile,
      );

      await _localDataSource.cacheUser(updatedModel);
      return Result.success(updatedModel.toEntity());
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to switch role: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _localDataSource.clearUser();
      return Result.success(null);
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Sign out failed: ${e.toString()}'));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _localDataSource.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}

import 'package:flutter/foundation.dart';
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
      final syncedUser = await _syncOnboarding(userModel);
      await _localDataSource.cacheUser(syncedUser);

      return Result.success(syncedUser.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
        UIErrorFailure(message: e.toString().contains('Invalid') ? e.toString().replaceAll('Exception: ', '') : 'Invalid email address or password. Access denied.'),
      );
    }
  }

  @override
  Future<Result<UserEntity>> loginWithGoogle({
    required String email,
    String? name,
    String? idToken,
    String? photoUrl,
  }) async {
    try {
      final res = await _remoteDataSource.loginWithGoogle(
        email: email,
        name: name,
        idToken: idToken,
        photoUrl: photoUrl,
      );
      final accessToken = res['accessToken'] as String;
      final refreshToken = res['refreshToken'] as String;
      final userModel = res['user'] as UserModel;

      await _localDataSource.saveAccessToken(accessToken);
      await _localDataSource.saveRefreshToken(refreshToken);
      final syncedUser = await _syncOnboarding(userModel);
      await _localDataSource.cacheUser(syncedUser);

      return Result.success(syncedUser.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
        UIErrorFailure(message: 'Google Sign-In failed: $e'),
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
      final syncedUser = await _syncOnboarding(userModel);
      await _localDataSource.cacheUser(syncedUser);

      return Result.success(syncedUser.toEntity());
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
      final syncedUser = await _syncOnboarding(userModel);
      await _localDataSource.cacheUser(syncedUser);

      return Result.success(syncedUser.toEntity());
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
      final cachedUser = await _localDataSource.getCachedUser();

      // If no token and no cached user exist, session is truly empty
      if ((token == null || token.isEmpty) && cachedUser == null) {
        return Result.success(null);
      }

      // If we have a cached user, use it immediately and attempt background sync
      if (cachedUser != null) {
        try {
          final freshUser = await _remoteDataSource
              .fetchCurrentUser(cachedUser.id)
              .timeout(const Duration(seconds: 4));
          await _localDataSource.cacheUser(freshUser);
          if (freshUser.onboardingCompleted && !_localDataSource.isOnboardingCompleted()) {
            await _localDataSource.saveOnboardingCompleted(true);
          }
          return Result.success(freshUser.toEntity());
        } on UnauthorizedError {
          // Token definitively revoked by auth service
          await _localDataSource.clearUser();
          return Result.success(null);
        } catch (e) {
          // Offline, timeout, or server unavailable: retain cached session so user stays logged in
          debugPrint('[AuthRepository] Online sync failed ($e). Retaining local user session.');
        }

        if (cachedUser.onboardingCompleted && !_localDataSource.isOnboardingCompleted()) {
          await _localDataSource.saveOnboardingCompleted(true);
        }
        return Result.success(cachedUser.toEntity());
      }

      // If token exists but cachedUser is null, attempt remote fetch
      if (token != null && token.isNotEmpty) {
        try {
          final freshUser = await _remoteDataSource.fetchCurrentUser('me');
          await _localDataSource.cacheUser(freshUser);
          return Result.success(freshUser.toEntity());
        } catch (_) {
          return Result.success(null);
        }
      }

      return Result.success(null);
    } catch (e) {
      try {
        final fallback = await _localDataSource.getCachedUser();
        if (fallback != null) return Result.success(fallback.toEntity());
      } catch (_) {}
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

  Future<UserModel> _syncOnboarding(UserModel userModel) async {
    final localDone = _localDataSource.isOnboardingCompleted();
    if (userModel.onboardingCompleted) {
      if (!localDone) {
        await _localDataSource.saveOnboardingCompleted(true);
      }
      return userModel;
    } else if (localDone) {
      try {
        await _remoteDataSource.updateOnboarding(onboardingCompleted: true);
        return UserModel(
          id: userModel.id,
          name: userModel.name,
          email: userModel.email,
          phone: userModel.phone,
          profileImage: userModel.profileImage,
          city: userModel.city,
          state: userModel.state,
          roles: userModel.roles,
          activeRole: userModel.activeRole,
          isProfileCompleted: userModel.isProfileCompleted,
          isVerified: userModel.isVerified,
          onboardingCompleted: true,
          preferredSports: userModel.preferredSports,
          createdAt: userModel.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
          playerProfile: userModel.playerProfile,
        );
      } catch (_) {
        return userModel;
      }
    }
    return userModel;
  }

  @override
  Future<Result<void>> updateOnboarding({
    bool? onboardingCompleted,
    List<String>? preferredSports,
  }) async {
    try {
      if (onboardingCompleted != null) {
        await _localDataSource.saveOnboardingCompleted(onboardingCompleted);
      }
      final token = await _localDataSource.getAccessToken();
      if (token != null && token.isNotEmpty) {
        await _remoteDataSource.updateOnboarding(
          onboardingCompleted: onboardingCompleted,
          preferredSports: preferredSports,
        );
        final cached = await _localDataSource.getCachedUser();
        if (cached != null) {
          final updated = UserModel(
            id: cached.id,
            name: cached.name,
            email: cached.email,
            phone: cached.phone,
            profileImage: cached.profileImage,
            city: cached.city,
            state: cached.state,
            roles: cached.roles,
            activeRole: cached.activeRole,
            isProfileCompleted: cached.isProfileCompleted,
            isVerified: cached.isVerified,
            onboardingCompleted: onboardingCompleted ?? cached.onboardingCompleted,
            preferredSports: preferredSports ?? cached.preferredSports,
            createdAt: cached.createdAt,
            updatedAt: DateTime.now().toIso8601String(),
            playerProfile: cached.playerProfile,
          );
          await _localDataSource.cacheUser(updated);
        }
      }
      return Result.success(null);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getOnboardingStatus() async {
    try {
      final token = await _localDataSource.getAccessToken();
      if (token == null || token.isEmpty) {
        return Result.success({
          'onboardingCompleted': _localDataSource.isOnboardingCompleted(),
          'preferredSports': <String>[],
        });
      }
      final data = await _remoteDataSource.getOnboardingStatus();
      final isDone = data['onboardingCompleted'] as bool? ?? false;
      if (isDone) {
        await _localDataSource.saveOnboardingCompleted(true);
      }
      return Result.success(data);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}

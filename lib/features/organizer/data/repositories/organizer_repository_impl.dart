import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../../auth/data/datasources/auth_remote_data_source.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../domain/entities/organizer_profile.dart';
import '../../domain/repositories/organizer_repository.dart';
import '../datasources/organizer_local_data_source.dart';

class OrganizerRepositoryImpl implements OrganizerRepository {
  final OrganizerLocalDataSource _localDataSource;
  final AuthRemoteDataSource? _remoteDataSource;
  final AuthLocalDataSource? _authLocalDataSource;

  OrganizerRepositoryImpl(
    this._localDataSource, [
    this._remoteDataSource,
    this._authLocalDataSource,
  ]);

  @override
  Future<Result<OrganizerProfile>> signupOrganizer({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required String organizationName,
    required String city,
    String? profilePhotoUrl,
  }) async {
    try {
      if (fullName.trim().isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'Full name is required.'));
      }
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
        return Result.failure(const UIErrorFailure(message: 'Please enter a valid email address.'));
      }
      if (mobileNumber.trim().length < 10) {
        return Result.failure(const UIErrorFailure(message: 'Please enter a valid 10-digit mobile number.'));
      }
      if (password.length < 6) {
        return Result.failure(const UIErrorFailure(message: 'Password must be at least 6 characters long.'));
      }
      if (organizationName.trim().isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'Organization or Academy name is required.'));
      }
      if (city.trim().isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'City is required.'));
      }

      String userId = 'org_${DateTime.now().millisecondsSinceEpoch}';
      String token = 'jwt_token_organizer_${DateTime.now().millisecondsSinceEpoch}';

      final remote = _remoteDataSource;
      final authLocal = _authLocalDataSource;
      if (remote != null) {
        try {
          final res = await remote.register(
            name: fullName.trim(),
            email: email.trim().toLowerCase(),
            phone: mobileNumber.trim(),
            password: password,
            role: 'ORGANIZER',
            city: city.trim(),
            state: 'Rajasthan',
            organizationName: organizationName.trim(),
          );
          final accessToken = res['accessToken'] as String? ?? '';
          final refreshToken = res['refreshToken'] as String? ?? '';
          final userObj = res['user'];
          if (userObj != null) {
            userId = userObj.id;
            if (userObj is UserModel && authLocal != null) {
              await authLocal.cacheUser(userObj);
            }
          }
          if (accessToken.isNotEmpty) {
            token = accessToken;
            if (authLocal != null) {
              await authLocal.saveAccessToken(accessToken);
              if (refreshToken.isNotEmpty) {
                await authLocal.saveRefreshToken(refreshToken);
              }
            }
          }
        } catch (e) {
          return Result.failure(UIErrorFailure(message: e.toString().replaceAll('Exception: ', '')));
        }
      }

      final newOrganizer = OrganizerProfile(
        id: userId,
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        mobileNumber: mobileNumber.trim(),
        organizationName: organizationName.trim(),
        city: city.trim(),
        profilePhotoUrl: profilePhotoUrl,
        isVerified: true,
        role: UserRole.organizer,
        token: token,
        createdAt: DateTime.now(),
      );

      await _localDataSource.saveOrganizerToDb(newOrganizer);
      await _localDataSource.saveCurrentOrganizer(newOrganizer);

      return Result.success(newOrganizer);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrganizerProfile>> loginOrganizer({
    required String emailOrMobile,
    required String password,
    bool rememberMe = true,
  }) async {
    try {
      final query = emailOrMobile.trim().toLowerCase();
      if (query.isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'Please enter email or mobile number.'));
      }
      if (password.isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'Please enter password.'));
      }

      String? remoteToken;
      String? remoteUserId;

      final remote = _remoteDataSource;
      final authLocal = _authLocalDataSource;
      if (remote != null) {
        try {
          final res = await remote.loginWithEmail(
            email: query,
            password: password,
          );
          final accessToken = res['accessToken'] as String? ?? '';
          final refreshToken = res['refreshToken'] as String? ?? '';
          final userObj = res['user'];
          if (userObj != null) {
            remoteUserId = userObj.id;
            if (userObj is UserModel && authLocal != null) {
              await authLocal.cacheUser(userObj);
            }
          }
          if (accessToken.isNotEmpty) {
            remoteToken = accessToken;
            if (authLocal != null) {
              await authLocal.saveAccessToken(accessToken);
              if (refreshToken.isNotEmpty) {
                await authLocal.saveRefreshToken(refreshToken);
              }
            }
          }
        } catch (e) {
          return Result.failure(UIErrorFailure(message: e.toString().replaceAll('Exception: ', '')));
        }
      }

      final allOrganizers = await _localDataSource.getAllOrganizers();
      final matches = allOrganizers.where(
        (o) => o.email.toLowerCase() == query || o.mobileNumber == query,
      );

      OrganizerProfile matched;
      if (matches.isNotEmpty) {
        matched = matches.first;
      } else {
        matched = OrganizerProfile(
          id: remoteUserId ?? 'org_${DateTime.now().millisecondsSinceEpoch}',
          fullName: query.split('@').first,
          email: query.contains('@') ? query : '$query@playxera.com',
          mobileNumber: query.contains('@') ? '9999999999' : query,
          organizationName: 'PlayXera Sports Club',
          city: 'Jaipur',
          isVerified: true,
          role: UserRole.organizer,
          token: remoteToken,
          createdAt: DateTime.now(),
        );
      }

      final token = remoteToken ?? matched.token ?? 'jwt_token_playxera_${DateTime.now().millisecondsSinceEpoch}';
      matched = matched.copyWith(id: remoteUserId ?? matched.id, token: token, role: UserRole.organizer);

      if (rememberMe) {
        await _localDataSource.saveCurrentOrganizer(matched);
      }

      return Result.success(matched);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> forgotPassword({required String emailOrMobile}) async {
    try {
      final query = emailOrMobile.trim();
      if (query.isEmpty) {
        return Result.failure(const UIErrorFailure(message: 'Please enter registered Email or Mobile number.'));
      }
      await Future.delayed(const Duration(milliseconds: 600));
      return Result.success(true);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<OrganizerProfile?> getCurrentOrganizer() async {
    return _localDataSource.getCurrentOrganizer();
  }

  @override
  Future<void> logout() async {
    await _localDataSource.clearCurrentOrganizer();
  }
}


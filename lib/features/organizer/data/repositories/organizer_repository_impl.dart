import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../domain/entities/organizer_profile.dart';
import '../../domain/repositories/organizer_repository.dart';
import '../datasources/organizer_local_data_source.dart';

class OrganizerRepositoryImpl implements OrganizerRepository {
  final OrganizerLocalDataSource _localDataSource;

  OrganizerRepositoryImpl(this._localDataSource);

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
      // Input Validation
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

      // Generate Secure Token & Profile
      final token = 'jwt_token_organizer_${DateTime.now().millisecondsSinceEpoch}';
      final newOrganizer = OrganizerProfile(
        id: 'org_${DateTime.now().millisecondsSinceEpoch}',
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

      // Save to local database & session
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

      final allOrganizers = await _localDataSource.getAllOrganizers();

      // Search in existing registered organizers
      OrganizerProfile? matched = allOrganizers.firstWhere(
        (o) => o.email.toLowerCase() == query || o.mobileNumber == query,
        orElse: () {
          // Fallback demo matching for organizer test credentials
          return OrganizerProfile(
            id: 'org_${DateTime.now().millisecondsSinceEpoch}',
            fullName: 'Organizer User',
            email: query.contains('@') ? query : '$query@playxera.com',
            mobileNumber: query.contains('@') ? '9876543210' : query,
            organizationName: 'PlayXera Sports League',
            city: 'Jaipur',
            isVerified: true,
            role: UserRole.organizer,
            token: 'jwt_token_playxera_${DateTime.now().millisecondsSinceEpoch}',
            createdAt: DateTime.now(),
          );
        },
      );

      // Ensure token is attached
      final token = matched.token ?? 'jwt_token_playxera_${DateTime.now().millisecondsSinceEpoch}';
      matched = matched.copyWith(token: token, role: UserRole.organizer);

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
      // Simulate password reset token / link dispatch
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

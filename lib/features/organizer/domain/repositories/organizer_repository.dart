import '../../../../core/utils/result.dart';
import '../entities/organizer_profile.dart';

abstract class OrganizerRepository {
  Future<Result<OrganizerProfile>> signupOrganizer({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required String organizationName,
    required String city,
    String? profilePhotoUrl,
  });

  Future<Result<OrganizerProfile>> loginOrganizer({
    required String emailOrMobile,
    required String password,
    bool rememberMe = true,
  });

  Future<Result<bool>> forgotPassword({
    required String emailOrMobile,
  });

  Future<OrganizerProfile?> getCurrentOrganizer();

  Future<void> logout();
}

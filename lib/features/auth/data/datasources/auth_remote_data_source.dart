import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user_role.dart';
import '../models/player_profile_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> loginWithEmail({required String email, required String password});
  Future<void> sendOtp(String phone);
  Future<Map<String, dynamic>> verifyOtp(
      {required String phone, required String otp});
  Future<UserModel> completeProfile({
    required String userId,
    required String name,
    required String city,
    required String state,
    required List<UserRole> roles,
    List<String>? preferredSports,
  });
  Future<UserModel> fetchCurrentUser(String userId);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  @override
  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _apiClient.post('/auth/login', data: {
        'identifier': email,
        'password': password,
      });

      final resData = res is Map && res.containsKey('data') ? res['data'] : res;
      final accessToken = resData['accessToken'] as String;
      final refreshToken = resData['refreshToken'] as String;
      final userModel = UserModel.fromJson(resData['user']);

      return {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': userModel,
      };
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw const UnauthorizedError(
        message: 'Invalid email address or password. Access denied.',
      );
    }
  }
  final ApiClient _apiClient;

  ApiClient get apiClient => _apiClient;

  AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<void> sendOtp(String phone) async {
    // Simulated remote OTP dispatch. Prepares for API POST /auth/send-otp
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    // Simulated Remote verification. In real backend integration:
    // final response = await _apiClient.post('/auth/verify-otp', data: {'phone': phone, 'otp': otp});
    await Future.delayed(const Duration(milliseconds: 600));

    final String userId = 'usr_${phone.replaceAll(RegExp(r'\D'), '')}';
    final mockUser = UserModel(
      id: userId,
      name: '',
      phone: phone,
      roles: ['PLAYER'],
      activeRole: 'PLAYER',
      isProfileCompleted: false,
      isVerified: true,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    return {
      'accessToken': 'jwt_access_token_placeholder_$userId',
      'refreshToken': 'jwt_refresh_token_placeholder_$userId',
      'user': mockUser,
    };
  }

  @override
  Future<UserModel> completeProfile({
    required String userId,
    required String name,
    required String city,
    required String state,
    required List<UserRole> roles,
    List<String>? preferredSports,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final playerProfile = PlayerProfileModel(
      playerId: 'player_$userId',
      name: name,
      city: city,
      state: state,
      preferredSports: preferredSports ?? ['Cricket', 'Football'],
      skillLevel: 'beginner',
      joinedDate: DateTime.now().toIso8601String(),
    );

    final roleStrings = roles.map((r) => r.value).toList();

    return UserModel(
      id: userId,
      name: name,
      phone: '+919876543210',
      city: city,
      state: state,
      roles: roleStrings,
      activeRole: roleStrings.first,
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      playerProfile: playerProfile,
    );
  }

  @override
  Future<UserModel> fetchCurrentUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return UserModel(
      id: userId,
      name: 'Sports Player',
      phone: '+919876543210',
      city: 'Bengaluru',
      state: 'Karnataka',
      roles: ['PLAYER'],
      activeRole: 'PLAYER',
      isProfileCompleted: true,
      isVerified: true,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
}

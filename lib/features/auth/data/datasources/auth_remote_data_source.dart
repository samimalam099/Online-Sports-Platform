import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user_role.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> loginWithEmail({required String email, required String password});
  Future<Map<String, dynamic>> loginWithGoogle({
    required String email,
    String? name,
    String? idToken,
    String? photoUrl,
  });
  Future<Map<String, dynamic>> register({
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
  Future<UserModel> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  });
  Future<UserModel> fetchCurrentUser(String userId);
  Future<Map<String, dynamic>> updateOnboarding({
    bool? onboardingCompleted,
    List<String>? preferredSports,
  });
  Future<Map<String, dynamic>> getOnboardingStatus();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  ApiClient get apiClient => _apiClient;

  AuthRemoteDataSourceImpl(this._apiClient);

  Map<String, dynamic> _unwrapData(dynamic res) {
    if (res is! Map) return {};
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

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

      final data = _unwrapData(res);
      final accessToken = data['accessToken']?.toString() ?? '';
      final refreshToken = data['refreshToken']?.toString() ?? '';
      final userRaw = data['user'];
      final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : <String, dynamic>{};
      final userModel = UserModel.fromJson(userMap);

      return {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': userModel,
      };
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw UnauthorizedError(
        message: e.toString().contains('Invalid') ? e.toString().replaceAll('Exception: ', '') : 'Invalid email address or password. Access denied.',
      );
    }
  }

    @override
  Future<Map<String, dynamic>> loginWithGoogle({
    required String email,
    String? name,
    String? idToken,
    String? photoUrl,
  }) async {
    try {
      final res = await _apiClient.post('/auth/google', data: {
        'email': email,
        if (name != null) 'name': name,
        if (idToken != null) 'idToken': idToken,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });

      final data = _unwrapData(res);
      final accessToken = data['accessToken']?.toString() ?? '';
      final refreshToken = data['refreshToken']?.toString() ?? '';
      final userRaw = data['user'];
      final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : <String, dynamic>{};
      final userModel = UserModel.fromJson(userMap);

      return {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': userModel,
      };
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw UnauthorizedError(
        message: e.toString().contains('deactivated') ? 'Account is deactivated. Please contact support.' : 'Google Sign-In failed. Please try again.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> register({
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
    final payload = <String, dynamic>{
      'name': name,
      'email': email,
      'mobile': phone,
      'password': password,
      'role': role,
      'city': city,
      'state': state,
    };
    if (organizationName != null && organizationName.isNotEmpty) {
      payload['organizationName'] = organizationName;
    }
    if (specialization != null && specialization.isNotEmpty) {
      payload['specialization'] = specialization;
    }

    final res = await _apiClient.post('/auth/register', data: payload);
    final data = _unwrapData(res);

    final accessToken = data['accessToken']?.toString() ?? '';
    final refreshToken = data['refreshToken']?.toString() ?? '';
    final userRaw = data['user'];
    final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : <String, dynamic>{};
    final userModel = UserModel.fromJson(userMap);

    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'user': userModel,
    };
  }

  @override
  Future<void> sendOtp(String phone) async {
    try {
      await _apiClient.post('/auth/send-otp', data: {'phone': phone});
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final res = await _apiClient.post('/auth/verify-otp', data: {'phone': phone, 'otp': otp});
      final data = _unwrapData(res);
      final accessToken = data['accessToken']?.toString() ?? '';
      final refreshToken = data['refreshToken']?.toString() ?? '';
      final userRaw = data['user'];
      final userMap = userRaw is Map ? Map<String, dynamic>.from(userRaw) : <String, dynamic>{};
      final userModel = UserModel.fromJson(userMap);

      return {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': userModel,
      };
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkError(message: 'Backend server is offline or unreachable. Verification failed.');
    }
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
    try {
      final res = await _apiClient.patch('/users/me', data: {
        'name': name,
        'city': city,
        'state': state,
        'preferredSport': preferredSports?.firstOrNull ?? 'Cricket',
      });
      final data = _unwrapData(res);
      if (data.isNotEmpty) {
        return UserModel.fromJson(data);
      }
      throw const ServerError(message: 'Failed to complete profile on server.');
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }

  @override
  Future<UserModel> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  }) async {
    try {
      final res = await _apiClient.patch('/users/me', data: {
        'preferredSport': preferredSport,
        'primaryPosition': primaryPosition,
      });
      final data = _unwrapData(res);
      if (data.isNotEmpty) {
        return UserModel.fromJson(data);
      }
      throw const ServerError(message: 'Failed to update sport profile on server.');
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }

  @override
  Future<UserModel> fetchCurrentUser(String userId) async {
    try {
      final res = await _apiClient.get('/users/me');
      final data = _unwrapData(res);
      if (data.isNotEmpty) {
        return UserModel.fromJson(data);
      }
      throw const ServerError(message: 'User session not found on server.');
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }

  @override
  Future<Map<String, dynamic>> updateOnboarding({
    bool? onboardingCompleted,
    List<String>? preferredSports,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (onboardingCompleted != null) {
        payload['onboardingCompleted'] = onboardingCompleted;
      }
      if (preferredSports != null) {
        payload['preferredSports'] = preferredSports;
      }
      final res = await _apiClient.patch('/users/me/onboarding', data: payload);
      return _unwrapData(res);
    } catch (e) {
      if (e is AppException) rethrow;
      throw const NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }

  @override
  Future<Map<String, dynamic>> getOnboardingStatus() async {
    try {
      final res = await _apiClient.get('/users/me/onboarding');
      return _unwrapData(res);
    } catch (e) {
      if (e is AppException) rethrow;
      throw const NetworkError(message: 'Backend server is offline or unreachable.');
    }
  }
}

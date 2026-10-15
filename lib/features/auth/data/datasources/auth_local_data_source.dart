import 'dart:convert';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/storage/storage_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveAccessToken(String token);
  Future<String?> getAccessToken();
  Future<void> saveRefreshToken(String token);
  Future<String?> getRefreshToken();
  Future<void> clearTokens();

  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearUser();
  bool isOnboardingCompleted();
  Future<void> saveOnboardingCompleted(bool completed);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService _secureStorage;
  final StorageService _storageService;

  static const String _userCacheKey = 'CACHED_USER_JSON';

  AuthLocalDataSourceImpl({
    required SecureStorageService secureStorage,
    required StorageService storageService,
  })  : _secureStorage = secureStorage,
        _storageService = storageService;

  @override
  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(AppConstants.authTokenKey, token);
  }

  @override
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(AppConstants.authTokenKey);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(AppConstants.refreshTokenKey, token);
  }

  @override
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(AppConstants.refreshTokenKey);
  }

  @override
  Future<void> clearTokens() async {
    await _secureStorage.delete(AppConstants.authTokenKey);
    await _secureStorage.delete(AppConstants.refreshTokenKey);
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    final jsonStr = jsonEncode(user.toJson());
    await _storageService.setString(_userCacheKey, jsonStr);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final jsonStr = _storageService.getString(_userCacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      return UserModel.fromJson(jsonMap);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearUser() async {
    await _storageService.remove(_userCacheKey);
    await clearTokens();
  }

  @override
  bool isOnboardingCompleted() {
    return _storageService.getBool(AppConstants.onboardingCompletedKey) ?? false;
  }

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    await _storageService.setBool(AppConstants.onboardingCompletedKey, completed);
  }
}

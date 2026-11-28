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
    try {
      await _secureStorage.write(AppConstants.authTokenKey, token);
    } catch (_) {}
    await _storageService.setString(AppConstants.authTokenKey, token);
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      final token = await _secureStorage.read(AppConstants.authTokenKey);
      if (token != null && token.isNotEmpty) {
        return token;
      }
    } catch (_) {}
    return _storageService.getString(AppConstants.authTokenKey);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    try {
      await _secureStorage.write(AppConstants.refreshTokenKey, token);
    } catch (_) {}
    await _storageService.setString(AppConstants.refreshTokenKey, token);
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      final token = await _secureStorage.read(AppConstants.refreshTokenKey);
      if (token != null && token.isNotEmpty) {
        return token;
      }
    } catch (_) {}
    return _storageService.getString(AppConstants.refreshTokenKey);
  }

  @override
  Future<void> clearTokens() async {
    try {
      await _secureStorage.delete(AppConstants.authTokenKey);
      await _secureStorage.delete(AppConstants.refreshTokenKey);
    } catch (_) {}
    await _storageService.remove(AppConstants.authTokenKey);
    await _storageService.remove(AppConstants.refreshTokenKey);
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
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map) {
        final Map<String, dynamic> jsonMap = Map<String, dynamic>.from(decoded);
        return UserModel.fromJson(jsonMap);
      }
      return null;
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

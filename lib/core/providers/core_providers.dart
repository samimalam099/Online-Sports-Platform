import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';
import '../network/dio_client.dart';
import '../storage/secure_storage_service.dart';
import '../storage/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
      'storageServiceProvider must be overridden in ProviderScope');
});

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final sessionExpiredSignalProvider = StateProvider<int>((ref) => 0);

final dioClientProvider = Provider<DioClient>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return DioClient(
    secureStorage,
    onSessionExpired: () async {
      try {
        final storage = ref.read(storageServiceProvider);
        await storage.remove(AppConstants.authTokenKey);
        await storage.remove(AppConstants.refreshTokenKey);
        await storage.remove('CACHED_USER_JSON');
      } catch (_) {}
      ref.read(sessionExpiredSignalProvider.notifier).state++;
    },
  );
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ApiClient(dioClient);
});

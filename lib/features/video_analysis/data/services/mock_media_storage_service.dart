import '../../domain/services/media_storage_service.dart';

class MockMediaStorageService implements MediaStorageService {
  @override
  Future<String> createUploadUrl(String objectKey) async {
    return 'https://storage.sportsplatform.com/upload/signed?key=$objectKey&expires=3600';
  }

  @override
  Future<String> getPlaybackUrl(String objectKey,
      {Duration expiry = const Duration(hours: 1)}) async {
    return 'https://storage.sportsplatform.com/playback/signed?key=$objectKey&token=secure_signed_token';
  }

  @override
  Future<bool> deleteObject(String objectKey) async {
    return true;
  }
}

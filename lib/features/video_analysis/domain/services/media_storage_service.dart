abstract class MediaStorageService {
  Future<String> createUploadUrl(String objectKey);
  Future<String> getPlaybackUrl(String objectKey,
      {Duration expiry = const Duration(hours: 1)});
  Future<bool> deleteObject(String objectKey);
}

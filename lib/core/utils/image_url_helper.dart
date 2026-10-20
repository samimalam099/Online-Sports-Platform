import '../../app/config/env_config.dart';

class ImageUrlHelper {
  static String normalize(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final trimmed = url.trim();
    final activeBase = EnvConfig.instance.apiBaseUrl.replaceAll('/api/v1', '');

    if (trimmed.startsWith('/uploads') || trimmed.startsWith('/public')) {
      return '$activeBase$trimmed';
    }

    if (trimmed.contains('/uploads') || trimmed.contains('/public')) {
      return trimmed
          .replaceFirst('http://127.0.0.1:3000', activeBase)
          .replaceFirst('http://localhost:3000', activeBase)
          .replaceFirst('http://10.0.2.2:3000', activeBase);
    }

    return trimmed;
  }
}

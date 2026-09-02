import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';

class DeviceToken {
  final String id;
  final String userId;
  final String token;
  final DevicePlatform platform;
  final String appVersion;
  final DateTime lastSeenAt;
  final DeviceTokenStatus status;

  const DeviceToken({
    required this.id,
    required this.userId,
    required this.token,
    required this.platform,
    required this.appVersion,
    required this.lastSeenAt,
    this.status = DeviceTokenStatus.active,
  });

  bool get isActive => status == DeviceTokenStatus.active;
}

class DeviceRegistration {
  final String id;
  final String userId;
  final String deviceId;
  final String pushToken;
  final String platform; // e.g. "android", "ios", "web"
  final String appVersion;
  final DateTime lastSeenAt;
  final bool isActive;

  const DeviceRegistration({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.pushToken,
    required this.platform,
    required this.appVersion,
    required this.lastSeenAt,
    required this.isActive,
  });

  DeviceRegistration copyWith({
    String? id,
    String? userId,
    String? deviceId,
    String? pushToken,
    String? platform,
    String? appVersion,
    DateTime? lastSeenAt,
    bool? isActive,
  }) {
    return DeviceRegistration(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      deviceId: deviceId ?? this.deviceId,
      pushToken: pushToken ?? this.pushToken,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

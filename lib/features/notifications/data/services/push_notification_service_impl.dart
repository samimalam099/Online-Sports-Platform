import 'dart:async';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/device_token.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/services/push_notification_service.dart';
import '../datasources/notification_remote_data_source.dart';

class PushNotificationServiceImpl implements PushNotificationService {
  final NotificationRemoteDataSource? _remoteDataSource;
  final StreamController<AppNotification> _controller =
      StreamController<AppNotification>.broadcast();

  PushPermissionStatus _status = PushPermissionStatus.notRequested;

  PushNotificationServiceImpl([this._remoteDataSource]);

  @override
  Future<void> initialize() async {
    _status = PushPermissionStatus.notRequested;
  }

  @override
  Future<PushPermissionStatus> requestPermission() async {
    _status = PushPermissionStatus.granted;
    if (_remoteDataSource != null) {
      try {
        final token = await getToken();
        if (token != null) {
          await _remoteDataSource!.registerDevice(DeviceToken(
            id: 'tok_${DateTime.now().millisecondsSinceEpoch}',
            userId: 'current_user',
            token: token,
            platform: DevicePlatform.android,
            appVersion: '1.0.0',
            lastSeenAt: DateTime.now(),
          ));
        }
      } catch (_) {}
    }
    return _status;
  }

  @override
  Future<String?> getToken() async {
    return 'fcm_device_token_live';
  }

  @override
  Future<void> handleNotification(AppNotification notification) async {
    _controller.add(notification);
  }

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}

  @override
  Stream<AppNotification> get notificationStream => _controller.stream;
}

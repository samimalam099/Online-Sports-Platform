import 'dart:async';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/services/push_notification_service.dart';

class MockPushNotificationService implements PushNotificationService {
  final StreamController<AppNotification> _controller =
      StreamController<AppNotification>.broadcast();

  PushPermissionStatus _status = PushPermissionStatus.notRequested;

  @override
  Future<void> initialize() async {
    _status = PushPermissionStatus.notRequested;
  }

  @override
  Future<PushPermissionStatus> requestPermission() async {
    _status = PushPermissionStatus.granted;
    return _status;
  }

  @override
  Future<String?> getToken() async {
    return 'mock_push_token_fcm_xyz123';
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

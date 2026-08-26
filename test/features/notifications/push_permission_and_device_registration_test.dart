import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/services/mock_push_notification_service.dart';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';

void main() {
  group('MockPushNotificationService Push Permission & Stream Tests', () {
    late MockPushNotificationService pushService;

    setUp(() {
      pushService = MockPushNotificationService();
    });

    test('requestPermission returns granted status and getToken provides token',
        () async {
      final status = await pushService.requestPermission();
      expect(status, equals(PushPermissionStatus.granted));

      final token = await pushService.getToken();
      expect(token, isNotNull);
      expect(token, contains('mock_push_token'));
    });

    test('handleNotification pushes AppNotification onto notification stream',
        () async {
      final notif = AppNotification(
        id: 'n_push_1',
        userId: 'usr_1',
        type: NotificationType.marketplace,
        title: 'Order Delivered',
        body: 'Your package has arrived.',
        createdAt: DateTime.now(),
      );

      final expectation = expectLater(
        pushService.notificationStream,
        emits(predicate<AppNotification>((n) => n.id == 'n_push_1')),
      );

      await pushService.handleNotification(notif);
      await expectation;
    });
  });
}

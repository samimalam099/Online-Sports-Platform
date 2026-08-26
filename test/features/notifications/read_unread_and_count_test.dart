import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:sports_platform/features/notifications/data/repositories/notification_repository_impl.dart';

void main() {
  group('Notification Read/Unread & Unread Count Tests', () {
    late NotificationRepositoryImpl notificationRepo;

    setUp(() {
      final dataSource = NotificationLocalDataSource();
      notificationRepo = NotificationRepositoryImpl(dataSource);
    });

    test(
        'getUnreadCount returns correct unread count and markRead updates state',
        () async {
      final initialUnread =
          await notificationRepo.getUnreadCount('current_user');
      expect(initialUnread, greaterThan(0));

      final notifications =
          await notificationRepo.getNotifications(userId: 'current_user');
      final unreadNotif = notifications.firstWhere((n) => !n.isRead);

      await notificationRepo.markRead(
        userId: 'current_user',
        notificationId: unreadNotif.id,
      );

      final newUnread = await notificationRepo.getUnreadCount('current_user');
      expect(newUnread, equals(initialUnread - 1));
    });

    test('markAllRead updates all unread notifications to read status',
        () async {
      await notificationRepo.markAllRead('current_user');
      final unreadCount = await notificationRepo.getUnreadCount('current_user');
      expect(unreadCount, equals(0));
    });
  });
}

import 'dart:async';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';

class RealtimeNotificationEvent {
  final String channel;
  final String entityId;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  RealtimeNotificationEvent({
    required this.channel,
    required this.entityId,
    required this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class MockRealtimeService {
  final StreamController<RealtimeNotificationEvent> _controller =
      StreamController<RealtimeNotificationEvent>.broadcast();
  final Set<String> _subscriptions = {};

  Stream<RealtimeNotificationEvent> get stream => _controller.stream;

  bool isConnected = true;

  void subscribe({required String channel, required String entityId}) {
    _subscriptions.add('$channel:$entityId');
  }

  void unsubscribe({required String channel, required String entityId}) {
    _subscriptions.remove('$channel:$entityId');
  }

  bool isSubscribed({required String channel, required String entityId}) {
    return _subscriptions.contains('$channel:$entityId');
  }

  void emit({
    required String channel,
    required String entityId,
    required Map<String, dynamic> data,
  }) {
    if (!isConnected) return;
    if (_subscriptions.contains('$channel:$entityId')) {
      _controller.add(
        RealtimeNotificationEvent(
          channel: channel,
          entityId: entityId,
          data: data,
        ),
      );
    }
  }

  void emitNotification(AppNotification notification) {
    if (!isConnected) return;
    _controller.add(
      RealtimeNotificationEvent(
        channel: 'user_${notification.userId}',
        entityId: notification.id,
        data: {
          'id': notification.id,
          'title': notification.title,
          'body': notification.body,
          'category': notification.category.name,
          'deepLink': notification.deepLink,
        },
      ),
    );
  }
}

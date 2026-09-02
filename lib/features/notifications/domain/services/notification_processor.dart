import 'dart:async';
import 'package:sports_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_preference.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_template.dart';
import 'package:sports_platform/features/notifications/domain/events/domain_event.dart';
import 'package:sports_platform/features/notifications/domain/events/event_bus.dart';

abstract class NotificationChannelSender {
  Future<void> send({
    required AppNotification notification,
    required NotificationChannel channel,
  });
}

class NotificationProcessor {
  final EventBus _eventBus;
  final NotificationPreference Function(String userId) _preferenceProvider;
  final NotificationTemplate Function(String eventType) _templateProvider;
  final NotificationChannelSender _sender;
  final Set<String> _deduplicationKeys = {};
  StreamSubscription<DomainEvent>? _subscription;

  NotificationProcessor({
    required EventBus eventBus,
    required NotificationPreference Function(String userId) preferenceProvider,
    required NotificationTemplate Function(String eventType) templateProvider,
    required NotificationChannelSender sender,
  })  : _eventBus = eventBus,
        _preferenceProvider = preferenceProvider,
        _templateProvider = templateProvider,
        _sender = sender {
    _init();
  }

  void _init() {
    _subscription = _eventBus.subscribe(_handleEvent);
  }

  void dispose() {
    _subscription?.cancel();
  }

  Future<void> _handleEvent(DomainEvent event) async {
    final userId = event.userId ?? 'current_user';
    final prefs = _preferenceProvider(userId);
    final template = _templateProvider(event.type);

    final title = template.formatTitle(event.payload);
    final body = template.formatBody(event.payload);

    final category = _resolveCategory(event.type);

    // Security & system alerts CANNOT be disabled
    final isSecurityOrSystem = category == NotificationCategory.system;

    final isCategoryEnabled =
        isSecurityOrSystem || _isCategoryAllowed(prefs, category);

    if (!isCategoryEnabled) return;

    final notification = AppNotification(
      id: 'notif_${event.id}_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      eventId: event.id,
      type: NotificationType.system,
      category: category,
      title: title,
      body: body,
      createdAt: event.createdAt,
      deepLink: event.payload['deepLink'] as String?,
      metadata: event.payload,
    );

    // Channel routing & Deduplication
    if (prefs.inAppEnabled) {
      await _dispatchWithDeduplication(notification, NotificationChannel.inApp);
    }
    if (prefs.pushEnabled) {
      await _dispatchWithDeduplication(notification, NotificationChannel.push);
    }
    await _dispatchWithDeduplication(
        notification, NotificationChannel.realtime);
  }

  Future<void> _dispatchWithDeduplication(
      AppNotification notification, NotificationChannel channel) async {
    final key =
        '${notification.eventId}_${notification.userId}_${channel.name}';
    if (_deduplicationKeys.contains(key)) return; // Deduplicated!

    _deduplicationKeys.add(key);
    await _sender.send(notification: notification, channel: channel);
  }

  bool _isCategoryAllowed(
      NotificationPreference prefs, NotificationCategory category) {
    switch (category) {
      case NotificationCategory.booking:
        return prefs.bookingAlerts;
      case NotificationCategory.academy:
        return prefs.academyAlerts;
      case NotificationCategory.coach:
        return prefs.coachAlerts;
      case NotificationCategory.tournament:
        return prefs.tournamentAlerts;
      case NotificationCategory.match:
        return prefs.matchAlerts;
      case NotificationCategory.marketplace:
        return prefs.marketplaceAlerts;
      case NotificationCategory.video:
        return prefs.videoAlerts;
      case NotificationCategory.ai:
        return prefs.aiAlerts;
      case NotificationCategory.system:
        return true;
    }
  }

  NotificationCategory _resolveCategory(String eventType) {
    if (eventType.startsWith('booking.')) return NotificationCategory.booking;
    if (eventType.startsWith('membership.') || eventType.startsWith('batch.')) {
      return NotificationCategory.academy;
    }
    if (eventType.startsWith('coach.')) return NotificationCategory.coach;
    if (eventType.startsWith('tournament.')) {
      return NotificationCategory.tournament;
    }
    if (eventType.startsWith('match.')) return NotificationCategory.match;
    if (eventType.startsWith('order.') ||
        eventType.startsWith('return.') ||
        eventType.startsWith('refund.')) {
      return NotificationCategory.marketplace;
    }
    if (eventType.startsWith('video.')) return NotificationCategory.video;
    if (eventType.startsWith('ai.')) return NotificationCategory.ai;
    return NotificationCategory.system;
  }
}

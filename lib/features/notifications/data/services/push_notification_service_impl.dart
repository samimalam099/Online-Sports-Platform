import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/device_token.dart';
import '../../domain/entities/notification_enums.dart';
import '../../domain/services/push_notification_service.dart';
import '../datasources/notification_remote_data_source.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/logger.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.debug('Handling a background FCM message: ${message.messageId}');
}

class PushNotificationServiceImpl implements PushNotificationService {
  final NotificationRemoteDataSource? _remoteDataSource;
  final String? Function()? _userIdProvider;
  final StreamController<AppNotification> _controller =
      StreamController<AppNotification>.broadcast();

  PushPermissionStatus _status = PushPermissionStatus.notRequested;
  FirebaseMessaging? _messaging;

  PushNotificationServiceImpl([this._remoteDataSource, this._userIdProvider]);

  @override
  Future<void> initialize() async {
    try {
      _messaging = FirebaseMessaging.instance;

      try {
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      } catch (_) {
        // Can be skipped on web / unsupported background isolates
      }

      // Foreground notification listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = _mapRemoteMessageToAppNotification(message);
        if (notification != null) {
          _controller.add(notification);
        }
      });

      // Notification click / open app handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final notification = _mapRemoteMessageToAppNotification(message);
        if (notification != null) {
          _controller.add(notification);
        }
      });

      AppLogger.info('PushNotificationService (FCM) initialized successfully');
    } catch (e) {
      AppLogger.warning('Firebase Messaging initialization skipped: $e');
    }
  }

  @override
  Future<PushPermissionStatus> requestPermission() async {
    try {
      _messaging ??= FirebaseMessaging.instance;
      final settings = await _messaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        _status = PushPermissionStatus.granted;
      } else {
        _status = PushPermissionStatus.denied;
      }

      final token = await getToken();
      final userId = _userIdProvider?.call();
      if (token != null &&
          _remoteDataSource != null &&
          userId != null &&
          userId.isNotEmpty) {
        try {
          await _remoteDataSource.registerDevice(DeviceToken(
            id: 'tok_${DateTime.now().millisecondsSinceEpoch}',
            userId: userId,
            token: token,
            platform: defaultTargetPlatform == TargetPlatform.iOS
                ? DevicePlatform.ios
                : DevicePlatform.android,
            appVersion: AppConstants.appVersion,
            lastSeenAt: DateTime.now(),
          ));
        } catch (_) {}
      }
    } catch (e) {
      AppLogger.warning('Could not request notification permissions: $e');
      _status = PushPermissionStatus.denied;
    }
    return _status;
  }

  @override
  Future<String?> getToken() async {
    try {
      _messaging ??= FirebaseMessaging.instance;
      return await _messaging!.getToken();
    } catch (e) {
      AppLogger.warning('Error fetching FCM token: $e');
      return null;
    }
  }

  @override
  Future<void> handleNotification(AppNotification notification) async {
    _controller.add(notification);
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    try {
      _messaging ??= FirebaseMessaging.instance;
      await _messaging!.subscribeToTopic(topic);
    } catch (e) {
      AppLogger.warning('Error subscribing to topic $topic: $e');
    }
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      _messaging ??= FirebaseMessaging.instance;
      await _messaging!.unsubscribeFromTopic(topic);
    } catch (e) {
      AppLogger.warning('Error unsubscribing from topic $topic: $e');
    }
  }

  @override
  Stream<AppNotification> get notificationStream => _controller.stream;

  AppNotification? _mapRemoteMessageToAppNotification(RemoteMessage message) {
    final title =
        message.notification?.title ?? message.data['title'] ?? 'New Notification';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final id =
        message.messageId ?? 'notif_${DateTime.now().millisecondsSinceEpoch}';

    return AppNotification(
      id: id,
      userId: message.data['userId']?.toString() ?? 'user',
      title: title.toString(),
      body: body.toString(),
      type: NotificationType.system,
      category: NotificationCategory.system,
      createdAt: DateTime.now(),
      deepLink: message.data['deepLink']?.toString(),
      metadata: message.data,
    );
  }
}

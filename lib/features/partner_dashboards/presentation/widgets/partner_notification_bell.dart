import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/domain/entities/notification_enums.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PartnerNotificationBell extends ConsumerWidget {
  final String title;
  final Set<NotificationCategory>? allowedCategories;

  const PartnerNotificationBell({
    super.key,
    this.title = 'Partner Notifications',
    this.allowedCategories,
  });

  String _formatRelativeTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCountAsync = ref.watch(unreadNotificationCountProvider);
    final notificationsAsync = ref.watch(notificationsListProvider);

    final allNotifications =
        notificationsAsync.valueOrNull ?? <AppNotification>[];
    final notifications = allowedCategories == null
        ? allNotifications
        : allNotifications
            .where((n) =>
                n.matchesDashboardScope(allowedCategories: allowedCategories!))
            .toList();
    final unreadCount = allowedCategories == null
        ? (unreadCountAsync.valueOrNull ?? 0)
        : notifications.where((n) => !n.isRead).length;

    return PopupMenuButton<String>(
      tooltip: context.tr('Notifications'),
      offset: const Offset(0, 48),
      onSelected: (val) {
        context.push(AppRoutes.notifications);
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            unreadCount > 0
                ? Icons.notifications_active_rounded
                : Icons.notifications_none_rounded,
            size: 24,
            color: unreadCount > 0 ? Colors.amber.shade800 : null,
          ),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      itemBuilder: (ctx) {
        final recentList = notifications.take(5).toList();

        return [
          PopupMenuItem(
            enabled: false,
            child: SizedBox(
              width: 290,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF0E395B),
                    ),
                  ),
                  if (notifications.isNotEmpty)
                    InkWell(
                      onTap: () async {
                        Navigator.pop(ctx);
                        try {
                          await ref
                              .read(notificationRepositoryProvider)
                              .markAllRead(userId: 'current_user');
                          ref.invalidate(unreadNotificationCountProvider);
                          ref.invalidate(notificationsListProvider);
                        } catch (_) {}
                      },
                      child: Text(
                        ctx.tr('Mark all read'),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const PopupMenuDivider(),
          if (recentList.isEmpty)
            PopupMenuItem(
              enabled: false,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    ctx.tr('No new partner notifications'),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
            )
          else
            ...recentList.map((n) {
              return PopupMenuItem<String>(
                value: n.id,
                child: Container(
                  width: 290,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!n.isRead)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: n.isRead
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatRelativeTime(n.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: '__view_all__',
            child: Center(
              child: Text(
                ctx.tr('View All Notifications →'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ];
      },
    );
  }
}

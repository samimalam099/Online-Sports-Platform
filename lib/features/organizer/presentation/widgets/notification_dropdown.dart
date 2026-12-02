import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/organizer_dashboard_data.dart';

class NotificationDropdown extends StatelessWidget {
  final List<OrganizerNotificationItem> notifications;
  final VoidCallback onClearAll;

  const NotificationDropdown({
    super.key,
    required this.notifications,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return PopupMenuButton<String>(
      tooltip: context.tr('notifications'),
      offset: const Offset(0, 48),
      onSelected: (val) {
        context.push(AppRoutes.notifications);
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: Stack(
        children: [
          const Icon(Icons.notifications_none_rounded, size: 24),
          if (unreadCount > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
      itemBuilder: (ctx) => [
        PopupMenuItem(
          enabled: false,
          child: SizedBox(
            width: 280,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ctx.tr('notifications'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (notifications.isNotEmpty)
                  InkWell(
                    onTap: onClearAll,
                    child: Text(
                      ctx.tr('Clear all'),
                      style: const TextStyle(fontSize: 12, color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const PopupMenuDivider(),
        if (notifications.isEmpty)
          PopupMenuItem(
            enabled: false,
            child: Text(ctx.tr('No new notifications'), style: const TextStyle(fontSize: 12)),
          )
        else
          ...notifications.map((n) {
            return PopupMenuItem(
              value: n.id,
              child: Container(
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
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  !n.isRead ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.timeAgo,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'view_all',
          child: Center(
            child: Text(
              ctx.tr('View All Notifications →'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

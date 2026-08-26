import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/notification_enums.dart';
import '../providers/notification_providers.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  NotificationType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationListProvider);
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final deepLinkService = ref.watch(deepLinkServiceProvider);

    final unreadCount = unreadAsync.when(
      data: (cnt) => cnt,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Notification Center'),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadCount Unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded),
            tooltip: 'Mark All as Read',
            onPressed: () {
              ref.read(notificationListProvider.notifier).markAllRead();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('All notifications marked as read.')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Notification Settings',
            onPressed: () => context.push(AppRoutes.notificationSettings),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedType == null,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedType = null);
                      ref
                          .read(notificationListProvider.notifier)
                          .loadNotifications(type: null);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Matches'),
                  selected: _selectedType == NotificationType.match,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedType = NotificationType.match);
                      ref
                          .read(notificationListProvider.notifier)
                          .loadNotifications(type: NotificationType.match);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Coaches'),
                  selected: _selectedType == NotificationType.coach,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedType = NotificationType.coach);
                      ref
                          .read(notificationListProvider.notifier)
                          .loadNotifications(type: NotificationType.coach);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Marketplace'),
                  selected: _selectedType == NotificationType.marketplace,
                  onSelected: (selected) {
                    if (selected) {
                      setState(
                          () => _selectedType = NotificationType.marketplace);
                      ref
                          .read(notificationListProvider.notifier)
                          .loadNotifications(
                              type: NotificationType.marketplace);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('AI / Video'),
                  selected: _selectedType == NotificationType.videoAnalysis,
                  onSelected: (selected) {
                    if (selected) {
                      setState(
                          () => _selectedType = NotificationType.videoAnalysis);
                      ref
                          .read(notificationListProvider.notifier)
                          .loadNotifications(
                              type: NotificationType.videoAnalysis);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: notificationsAsync.when(
              data: (notifications) {
                if (notifications.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications_none_rounded,
                            size: 64, color: Colors.grey),
                        AppSpacing.gapMd,
                        Text('No Notifications', style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          'You are all caught up! New sports alerts will appear here.',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final n = notifications[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: !n.isRead
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: !n.isRead
                              ? AppColors.primary.withAlpha(20)
                              : Colors.grey.shade200,
                          child: Icon(
                            _getIconForType(n.type),
                            color: !n.isRead ? AppColors.primary : Colors.grey,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(n.title, style: AppTypography.h3),
                            ),
                            if (!n.isRead)
                              const CircleAvatar(
                                radius: 4,
                                backgroundColor: AppColors.primary,
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSpacing.gapXs,
                            Text(n.body, style: AppTypography.bodyMedium),
                            AppSpacing.gapXs,
                            Text(
                              n.createdAt.toString().substring(0, 16),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          ref
                              .read(notificationListProvider.notifier)
                              .markRead(n.id);
                          if (n.deepLink != null) {
                            deepLinkService.navigate(context, n.deepLink!);
                          }
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.match:
        return Icons.sports_cricket_rounded;
      case NotificationType.tournament:
        return Icons.emoji_events_rounded;
      case NotificationType.coach:
        return Icons.person_rounded;
      case NotificationType.academy:
        return Icons.school_rounded;
      case NotificationType.venue:
        return Icons.place_rounded;
      case NotificationType.marketplace:
        return Icons.shopping_bag_rounded;
      case NotificationType.videoAnalysis:
        return Icons.auto_awesome_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sports_platform/features/notifications/domain/entities/notification_enums.dart';
import 'package:sports_platform/features/notifications/presentation/providers/notification_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsListProvider);
    final selectedCategory = ref.watch(selectedNotificationCategoryProvider);
    final unreadCountAsync = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'Notification Center',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            unreadCountAsync.when(
              data: (count) => count > 0
                  ? Badge(
                      label: Text('$count'),
                      backgroundColor: Colors.red,
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark All as Read',
            onPressed: () async {
              final repo = ref.read(notificationRepositoryProvider);
              await repo.markAllRead(userId: 'current_user');
              ref.invalidate(notificationsListProvider);
              ref.invalidate(unreadNotificationCountProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('All notifications marked as read.')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Notification Settings',
            onPressed: () => context.push('/notification-settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: selectedCategory == null,
                  onSelected: (_) {
                    ref
                        .read(selectedNotificationCategoryProvider.notifier)
                        .state = null;
                  },
                ),
                const SizedBox(width: 8),
                ...NotificationCategory.values.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.label),
                      selected: selectedCategory == cat,
                      onSelected: (selected) {
                        ref
                            .read(selectedNotificationCategoryProvider.notifier)
                            .state = selected ? cat : null;
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: notificationsAsync.when(
              data: (notifications) {
                if (notifications.isEmpty) {
                  return const Center(
                    child: Text('No notifications in this category.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final item = notifications[index];
                    return Card(
                      color: item.isRead ? Colors.white : Colors.blue.shade50,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.isRead
                              ? Colors.grey.shade300
                              : Colors.blue.shade200,
                          child: Icon(
                            _getCategoryIcon(item.category),
                            color: Colors.blue.shade900,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(item.body),
                            const SizedBox(height: 4),
                            Text(
                              item.createdAt.toString().split('.')[0],
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            item.isRead
                                ? Icons.mark_email_read_outlined
                                : Icons.mark_email_unread,
                            color: item.isRead ? Colors.grey : Colors.blue,
                          ),
                          onPressed: () async {
                            final repo =
                                ref.read(notificationRepositoryProvider);
                            await repo.markRead(item.id);
                            ref.invalidate(notificationsListProvider);
                            ref.invalidate(unreadNotificationCountProvider);
                          },
                        ),
                        onTap: () {
                          if (item.deepLink != null &&
                              item.deepLink!.isNotEmpty) {
                            context.push(item.deepLink!);
                          } else {
                            context.push('/notifications/${item.id}');
                          }
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.booking:
        return Icons.event_available;
      case NotificationCategory.academy:
        return Icons.school;
      case NotificationCategory.coach:
        return Icons.sports;
      case NotificationCategory.tournament:
        return Icons.emoji_events;
      case NotificationCategory.match:
        return Icons.scoreboard;
      case NotificationCategory.marketplace:
        return Icons.shopping_bag;
      case NotificationCategory.video:
        return Icons.video_library;
      case NotificationCategory.ai:
        return Icons.smart_toy;
      case NotificationCategory.system:
        return Icons.security;
    }
  }
}

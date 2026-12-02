import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';

import '../../../../core/localization/app_localizations.dart';
class ActivityList extends StatelessWidget {
  final List<ActivityItem> activities;

  const ActivityList({
    super.key,
    required this.activities,
  });

  IconData _getIconForType(String type) {
    switch (type) {
      case 'event_created':
        return Icons.emoji_events_outlined;
      case 'team_approved':
        return Icons.verified_rounded;
      case 'player_registered':
        return Icons.person_add_outlined;
      case 'captain_assigned':
        return Icons.stars_rounded;
      case 'match_created':
        return Icons.sports_soccer_rounded;
      case 'result_updated':
        return Icons.scoreboard_outlined;
      case 'event_published':
        return Icons.publish_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'event_created':
        return AppColors.primary;
      case 'team_approved':
        return AppColors.primaryGreen;
      case 'player_registered':
        return Colors.purple;
      case 'captain_assigned':
        return Colors.amber[800]!;
      case 'match_created':
        return Colors.blue;
      case 'result_updated':
        return Colors.teal;
      case 'event_published':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white.withAlpha(12) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, size: 20, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                context.tr('Recent Activity Stream'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (activities.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(context.tr('No recent activities recorded'),
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              separatorBuilder: (_, __) => const Divider(height: 16),
              itemBuilder: (ctx, index) {
                final act = activities[index];
                final icon = _getIconForType(act.iconType);
                final color = _getColorForType(act.iconType);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: color.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            act.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            act.timeAgo,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

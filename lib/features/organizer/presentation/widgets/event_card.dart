import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import 'event_details_modal.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';

import '../../../../core/localization/app_localizations.dart';
class EventCard extends StatelessWidget {
  final OrganizerEventItem event;
  final VoidCallback onView;
  final VoidCallback onManage;
  final VoidCallback? onDelete;

  const EventCard({
    super.key,
    required this.event,
    required this.onView,
    required this.onManage,
    this.onDelete,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'registration open':
        return AppColors.primaryGreen;
      case 'upcoming':
        return Colors.blue;
      case 'live':
        return Colors.red;
      case 'draft':
        return Colors.orange;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _getStatusColor(event.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          EventDetailsModal.show(context, event);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white.withAlpha(12) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withAlpha(60)),
                    ),
                    child: Text(
                      event.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: SportImageResolver.buildSportImage(
                      slugOrName: event.sport,
                      size: 16,
                      fallback: const Icon(Icons.sports_cricket_rounded, size: 14, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${event.sport} • ${event.format}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.groups_rounded, size: 14, color: Colors.purple),
                  const SizedBox(width: 4),
                  Text(
                    context.tr('{teamsCount} Teams', {'teamsCount': '${event.teamsCount}'}),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    event.date,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.venue,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        EventDetailsModal.show(context, event);
                      },
                      icon: const Icon(Icons.visibility_outlined, size: 14),
                      label: Text(context.tr('View Details'), style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        EventDetailsModal.show(context, event);
                      },
                      icon: const Icon(Icons.settings_suggest_rounded, size: 14),
                      label: Text(context.tr('Manage Event'), style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withAlpha(20),
                        foregroundColor: Colors.red,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      tooltip: context.tr('Delete Event'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

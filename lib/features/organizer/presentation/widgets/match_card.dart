import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import 'live_points_table_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class MatchCard extends StatelessWidget {
  final OrganizerMatchItem match;
  final VoidCallback onViewMatch;

  const MatchCard({
    super.key,
    required this.match,
    required this.onViewMatch,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dummyEvent = OrganizerEventItem(
      id: match.id,
      title: context.tr('{teamA} vs {teamB}', {'teamA': '${match.teamA}', 'teamB': '${match.teamB}'}),
      sport: match.sport,
      format: 'League Match',
      date: match.date,
      venue: match.venue,
      teamsCount: 16,
      status: 'Live',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withAlpha(12) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SportImageResolver.buildSportImage(
                    slugOrName: match.sport,
                    size: 24,
                    fallback: const Icon(Icons.sports_cricket_rounded, color: AppColors.primary, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('{teamA} vs {teamB}', {'teamA': '${match.teamA}', 'teamB': '${match.teamB}'}),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('{sport} • {date} at {time}', {'sport': '${match.sport}', 'date': '${match.date}', 'time': '${match.time}'}),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      match.venue,
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    LivePointsTableModal.show(context, dummyEvent);
                  },
                  icon: const Icon(Icons.leaderboard_rounded, size: 14, color: AppColors.primary),
                  label: Text(context.tr('Live Points Table'), style: TextStyle(fontSize: 11)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onViewMatch,
                  icon: const Icon(Icons.sensors_rounded, size: 14),
                  label: Text(context.tr('Live Score'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

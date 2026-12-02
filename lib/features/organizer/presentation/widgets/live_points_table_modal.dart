import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';

import '../../../../core/localization/app_localizations.dart';
class LivePointsTableModal extends StatelessWidget {
  final OrganizerEventItem event;

  const LivePointsTableModal({
    super.key,
    required this.event,
  });

  static Future<void> show(BuildContext context, OrganizerEventItem event) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LivePointsTableModal(event: event),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic Live Standings Data
    final List<({int rank, String team, int p, int w, int l, int t, String nrr, int pts, List<String> form})> standings = [];

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(80),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.leaderboard_rounded,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            context.tr('LIVE POINTS TABLE'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryGreen,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              context.tr('LIVE'),
                              style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        event.title,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Standings Table
          Expanded(
            child: standings.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.leaderboard_outlined, size: 48, color: Colors.grey),
                          SizedBox(height: 12),
                          Text(context.tr('No Points Table Data Available'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          SizedBox(height: 4),
                          Text(context.tr('Points table and team standings will update automatically as matches are played.'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Table Header Legend
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                        SizedBox(width: 30, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text(context.tr('TEAM'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        SizedBox(width: 26, child: Text('P', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
                        SizedBox(width: 26, child: Text('W', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
                        SizedBox(width: 26, child: Text('L', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
                        SizedBox(width: 48, child: Text(context.tr('NRR/GD'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center)),
                        SizedBox(width: 34, child: Text(context.tr('PTS'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary), textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Standings Rows
                  ...standings.map((s) {
                    final isTop2 = s.rank <= 2;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: isTop2
                            ? AppColors.primaryGreen.withAlpha(15)
                            : (isDark ? AppColors.darkSurfaceVariant : Colors.white),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isTop2
                              ? AppColors.primaryGreen.withAlpha(50)
                              : (isDark ? Colors.white12 : Colors.grey[300]!),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: CircleAvatar(
                              radius: 11,
                              backgroundColor: isTop2
                                  ? AppColors.primaryGreen
                                  : (isDark ? Colors.grey[800] : Colors.grey[200]),
                              child: Text(
                                '${s.rank}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isTop2 ? Colors.white : null,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              s.team,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isTop2 ? FontWeight.bold : FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 26, child: Text('${s.p}', style: const TextStyle(fontSize: 12), textAlign: TextAlign.center)),
                          SizedBox(width: 26, child: Text('${s.w}', style: const TextStyle(fontSize: 12, color: AppColors.primaryGreen, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                          SizedBox(width: 26, child: Text('${s.l}', style: const TextStyle(fontSize: 12, color: Colors.red), textAlign: TextAlign.center)),
                          SizedBox(width: 48, child: Text(s.nrr, style: const TextStyle(fontSize: 11), textAlign: TextAlign.center)),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${s.pts}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        context.tr('Qualifies for Semifinals / Finals Round'),
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

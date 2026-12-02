import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/app_card.dart';

final playerPerformanceOverviewProvider =
    FutureProvider.autoDispose.family<Map<String, dynamic>, String?>((ref, sportId) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final url = sportId != null && sportId.isNotEmpty
        ? '/players/me/performance?sportId=$sportId'
        : '/players/me/performance';
    final res = await apiClient.get(url);
    if (res is Map) {
      dynamic cur = res;
      while (cur is Map && cur.containsKey('data')) {
        cur = cur['data'];
      }
      if (cur is Map) {
        return Map<String, dynamic>.from(cur);
      }
      return Map<String, dynamic>.from(res);
    }
  } catch (e) {
    debugPrint('Error fetching performance: $e');
  }
  return {};
});

final playerGoalsRemoteProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/me/performance/goals');
    final raw = res is Map && res['data'] is List
        ? res['data'] as List
        : (res is Map && res['data'] is Map && res['data']['data'] is List
            ? res['data']['data'] as List
            : (res is List ? res : []));
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  } catch (e) {
    debugPrint('Error fetching goals: $e');
    return [];
  }
});

class SportPerformanceProfileSection extends ConsumerStatefulWidget {
  const SportPerformanceProfileSection({super.key});

  @override
  ConsumerState<SportPerformanceProfileSection> createState() =>
      _SportPerformanceProfileSectionState();
}

class _SportPerformanceProfileSectionState
    extends ConsumerState<SportPerformanceProfileSection> {
  String? _selectedSportId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final perfAsync = ref.watch(playerPerformanceOverviewProvider(_selectedSportId));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.insights_rounded,
                        color: AppColors.primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('Performance Profile'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: context.tr('Refresh'),
                onPressed: () {
                  ref.invalidate(playerPerformanceOverviewProvider(_selectedSportId));
                  ref.invalidate(playerGoalsRemoteProvider);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          perfAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                context.tr('Could not load performance stats: {error}', {'error': '$err'}),
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
            data: (data) {
              if (data.isEmpty) {
                return _buildEmptyState(context);
              }

              final totalMatches = (data['totalMatches'] as num?)?.toInt() ?? 0;
              final wins = (data['wins'] as num?)?.toInt() ?? 0;
              final winRate = (data['winPercentage'] as num?)?.toInt() ??
                  (totalMatches > 0 ? ((wins / totalMatches) * 100).round() : 0);

              final sportsList = (data['sportsParticipated'] as List?) ?? [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sport Selector Chips
                  if (sportsList.isNotEmpty) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(context.tr('All Sports')),
                            selected: _selectedSportId == null,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedSportId = null);
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          ...sportsList.map((s) {
                            final sport = Map<String, dynamic>.from(s as Map);
                            final sId = sport['id']?.toString();
                            final sName = sport['name']?.toString() ?? 'Sport';
                            final isSel = _selectedSportId == sId;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(context.tr(sName)),
                                selected: isSel,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedSportId = selected ? sId : null;
                                  });
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Overall Summary Row (Matches, Wins, Win Rate)
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.15,
                    children: [
                      _buildMetricTile(
                        context,
                        label: context.tr('matches'),
                        value: '$totalMatches',
                        icon: Icons.sports_score_rounded,
                        color: AppColors.primary,
                      ),
                      _buildMetricTile(
                        context,
                        label: context.tr('Wins'),
                        value: '$wins',
                        icon: Icons.emoji_events_rounded,
                        color: Colors.amber.shade700,
                      ),
                      _buildMetricTile(
                        context,
                        label: context.tr('Win Rate'),
                        value: '$winRate%',
                        icon: Icons.trending_up_rounded,
                        color: AppColors.primaryGreen,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.sports_rounded, size: 40, color: AppColors.primaryGreen),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('No Official Matches Recorded Yet'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('Your official performance profile, career averages, win rates, and verified badges will automatically calculate and appear here after your first completed match is finalized by an organizer.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

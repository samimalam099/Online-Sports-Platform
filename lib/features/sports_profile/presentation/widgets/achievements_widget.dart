import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/achievement.dart';
import '../providers/sports_profile_providers.dart';

class AchievementsWidget extends ConsumerWidget {
  final List<Achievement> achievements;

  const AchievementsWidget({
    super.key,
    required this.achievements,
  });

  static const List<({String id, String label, String icon})> _sportsCategories =
      [
    (id: 'all', label: 'All Sports', icon: '🏆'),
    (id: 'cricket', label: 'Cricket', icon: '🏏'),
    (id: 'football', label: 'Football', icon: '⚽'),
    (id: 'tennis', label: 'Tennis', icon: '🎾'),
    (id: 'badminton', label: 'Badminton', icon: '🏸'),
    (id: 'basketball', label: 'Basketball', icon: '🏀'),
    (id: 'volleyball', label: 'Volleyball', icon: '🏐'),
    (id: 'chess', label: 'Chess', icon: '♟️'),
    (id: 'athletics', label: 'Athletics', icon: '🏃'),
    (id: 'combat', label: 'Combat', icon: '🥊'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final activeSportFilter = ref.watch(achievementSportFilterProvider);
    final activeRarityFilter = ref.watch(achievementRarityFilterProvider);

    // Apply Filters
    final filtered = achievements.where((a) {
      final matchesSport = activeSportFilter == 'all' ||
          a.sportId.toLowerCase() == activeSportFilter.toLowerCase();
      final matchesRarity =
          activeRarityFilter == null || a.rarity == activeRarityFilter;
      return matchesSport && matchesRarity;
    }).toList();

    // Stats Counters
    final unlockedList = filtered.where((a) => !a.isLocked).toList();
    final lockedList = filtered.where((a) => a.isLocked).toList();
    final claimableList =
        unlockedList.where((a) => !a.isClaimed && !a.isLocked).toList();

    final verifiedCount =
        achievements.where((a) => a.verificationStatus == VerificationStatus.verified && !a.isLocked).length;
    final legendaryCount =
        achievements.where((a) => a.rarity == AchievementRarity.legendary && !a.isLocked).length;
    final epicCount =
        achievements.where((a) => a.rarity == AchievementRarity.epic && !a.isLocked).length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppColors.warning, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'MY ACHIEVEMENTS & BADGES',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 1),
                ),
                child: Text(
                  '${unlockedList.length} Unlocked',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Summary Stats Strip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSummaryBadge(
                  label: 'Verified',
                  count: '$verifiedCount',
                  color: const Color(0xFF16A34A),
                  icon: Icons.verified_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: 'Legendary',
                  count: '$legendaryCount',
                  color: const Color(0xFFD97706),
                  icon: Icons.military_tech_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: 'Epic',
                  count: '$epicCount',
                  color: const Color(0xFF9333EA),
                  icon: Icons.workspace_premium_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: 'In Progress',
                  count: '${lockedList.length}',
                  color: AppColors.textSecondary,
                  icon: Icons.timelapse_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Sport Category Filter Chips
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _sportsCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (ctx, index) {
                final cat = _sportsCategories[index];
                final isSelected = activeSportFilter == cat.id;

                return FilterChip(
                  showCheckmark: false,
                  avatar: Text(cat.icon, style: const TextStyle(fontSize: 12)),
                  label: Text(
                    cat.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  onSelected: (_) {
                    ref.read(achievementSportFilterProvider.notifier).state =
                        cat.id;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Cricket Batting Milestones & Career Stats Card (ONLY shown in Cricket tab)
          if (activeSportFilter == 'cricket')
            _buildCricketStatsCard(context),

          // Claim Banner Alert (If new ready to claim achievement exists)
          if (claimableList.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withAlpha(220),
                    const Color(0xFF1E3A8A),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(50),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Achievement Unlocked!',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          claimableList.first.title,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        _showClaimModal(context, ref, claimableList.first),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade400,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'CLAIM NOW',
                      style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Section 1: Unlocked Achievements
          Text(
            'UNLOCKED ACHIEVEMENTS (${unlockedList.length})',
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          if (unlockedList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Center(
                child: Text(
                  'No unlocked achievements in this filter.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: unlockedList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final ach = unlockedList[i];
                return _buildUnlockedAchievementCard(context, ref, ach);
              },
            ),

          const SizedBox(height: 20),

          // Section 2: Locked Achievements with Progress
          Text(
            'CAREER PROGRESS & GOALS (${lockedList.length})',
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          if (lockedList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Center(
                child: Text(
                  'No active progress goals in this filter.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: lockedList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final ach = lockedList[i];
                return _buildLockedProgressCard(context, ach);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryBadge({
    required String label,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(80), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          Text(
            count,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockedAchievementCard(
      BuildContext context, WidgetRef ref, Achievement ach) {
    final theme = Theme.of(context);
    final rarityColor = _getRarityColor(ach.rarity);

    return InkWell(
      onTap: () => _showCertificateModal(context, ach),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: rarityColor.withAlpha(120), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: rarityColor.withAlpha(15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Rarity Icon Badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [rarityColor.withAlpha(40), rarityColor.withAlpha(15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: rarityColor, width: 1.5),
              ),
              child: Center(
                child: Icon(
                  _getIconData(ach.iconName),
                  color: rarityColor,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ach.title,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: rarityColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ach.rarity.label.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: rarityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    ach.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (ach.relevantStats != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '📊 ${ach.relevantStats}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A).withAlpha(20),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ach.verificationStatus.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ),
                      if (ach.uniqueReferenceId != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ID: ${ach.uniqueReferenceId}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary.withAlpha(180),
                              fontFamily: 'Monospace',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (!ach.isClaimed)
              ElevatedButton(
                onPressed: () => _showClaimModal(context, ref, ach),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(60, 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('CLAIM',
                    style:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              )
            else
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedProgressCard(BuildContext context, Achievement ach) {
    final theme = Theme.of(context);
    final pct = (ach.progressPercentage * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withAlpha(50),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getIconData(ach.iconName),
                  size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ach.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${ach.rarity.label.toUpperCase()} • $pct%',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            ach.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ach.progressPercentage,
              minHeight: 6,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${ach.currentProgress} / ${ach.targetProgress} ${ach.progressUnit}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              Text(
                '🔥 Only ${ach.targetProgress - ach.currentProgress} ${ach.progressUnit} away!',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary.withAlpha(200),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showClaimModal(BuildContext context, WidgetRef ref, Achievement ach) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('🎉', style: TextStyle(fontSize: 28)),
            SizedBox(width: 8),
            Text('Achievement Unlocked!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ach.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(ach.description, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sport: ${ach.sportName}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  if (ach.matchOrTournamentName != null)
                    Text('Match: ${ach.matchOrTournamentName}',
                        style: const TextStyle(fontSize: 12)),
                  if (ach.relevantStats != null)
                    Text('Stats: ${ach.relevantStats}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.primary)),
                  Text('Status: ${ach.verificationStatus.label}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              final currentSet =
                  Set<String>.from(ref.read(claimedAchievementsStoreProvider));
              currentSet.add(ach.id);
              ref.read(claimedAchievementsStoreProvider.notifier).state =
                  currentSet;
              Navigator.of(ctx).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      '✓ Claimed ${ach.title}! Verified badge added to profile.'),
                  backgroundColor: const Color(0xFF16A34A),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('CLAIM & VERIFY'),
          ),
        ],
      ),
    );
  }

  void _showCertificateModal(BuildContext context, Achievement ach) {
    final rarityColor = _getRarityColor(ach.rarity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: rarityColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: rarityColor.withAlpha(60),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: rarityColor.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(_getIconData(ach.iconName),
                    size: 40, color: rarityColor),
              ),
              const SizedBox(height: 12),
              Text(
                'PLAYXERA OFFICIAL VERIFIED RECORD',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: rarityColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ach.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ach.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Divider(color: rarityColor.withAlpha(80)),
              const SizedBox(height: 12),
              _buildCertificateDetailRow(
                  'Sport / Discipline', ach.sportName),
              if (ach.matchOrTournamentName != null)
                _buildCertificateDetailRow(
                    'Tournament / League', ach.matchOrTournamentName!),
              if (ach.relevantStats != null)
                _buildCertificateDetailRow('Performance Stats', ach.relevantStats!),
              _buildCertificateDetailRow(
                  'Verification Status', ach.verificationStatus.label),
              if (ach.uniqueReferenceId != null)
                _buildCertificateDetailRow(
                    'Achievement ID', ach.uniqueReferenceId!),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('SHARE DIGITAL CERTIFICATE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Shared ${ach.title} certificate (ID: ${ach.uniqueReferenceId ?? "PX-001"})!'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCertificateDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return const Color(0xFF64748B);
      case AchievementRarity.uncommon:
        return const Color(0xFF16A34A);
      case AchievementRarity.rare:
        return const Color(0xFF2563EB);
      case AchievementRarity.epic:
        return const Color(0xFF9333EA);
      case AchievementRarity.legendary:
        return const Color(0xFFD97706);
    }
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'sports_cricket':
        return Icons.sports_cricket_rounded;
      case 'sports_soccer':
        return Icons.sports_soccer_rounded;
      case 'sports_tennis':
        return Icons.sports_tennis_rounded;
      case 'sports_basketball':
        return Icons.sports_basketball_rounded;
      case 'sports_volleyball':
        return Icons.sports_volleyball_rounded;
      case 'directions_run':
        return Icons.directions_run_rounded;
      case 'sports_mma':
        return Icons.sports_mma_rounded;
      case 'extension':
        return Icons.extension_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  Widget _buildCricketStatsCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(60), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏏', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                'CRICKET MILESTONES & CAREER STATS',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.8,
            children: [
              _buildCricketStatTile(context,
                  label: '100s', value: '2', color: const Color(0xFFD97706)),
              _buildCricketStatTile(context,
                  label: '50s', value: '7', color: const Color(0xFF2563EB)),
              _buildCricketStatTile(context,
                  label: 'Matches', value: '22', color: AppColors.primary),
              _buildCricketStatTile(context,
                  label: 'Runs', value: '760', color: const Color(0xFF16A34A)),
              _buildCricketStatTile(context,
                  label: 'Strike Rate',
                  value: '142.8',
                  color: const Color(0xFF9333EA)),
              _buildCricketStatTile(context,
                  label: '6s (Sixes)',
                  value: '38',
                  color: const Color(0xFFEA580C)),
              _buildCricketStatTile(context,
                  label: '4s (Fours)',
                  value: '64',
                  color: const Color(0xFF0284C7)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCricketStatTile(BuildContext context,
      {required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(50), width: 0.8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

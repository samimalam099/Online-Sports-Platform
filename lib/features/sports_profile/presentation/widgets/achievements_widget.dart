import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/achievement.dart';
import '../providers/sports_profile_providers.dart';

import '../../../../core/localization/app_localizations.dart';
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
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        color: AppColors.warning, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('MY ACHIEVEMENTS & BADGES'),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton.icon(
                onPressed: () => _showAddAchievementModal(context, ref),
                icon: const Icon(Icons.add_rounded, size: 14),
                label: Text(
                  context.tr('Add'),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 1),
                ),
                child: Text(
                  context.tr('{length} Unlocked', {'length': '${unlockedList.length}'}),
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
                  label: context.tr('Verified'),
                  count: '$verifiedCount',
                  color: const Color(0xFF16A34A),
                  icon: Icons.verified_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: context.tr('Legendary'),
                  count: '$legendaryCount',
                  color: const Color(0xFFD97706),
                  icon: Icons.military_tech_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: context.tr('Epic'),
                  count: '$epicCount',
                  color: const Color(0xFF9333EA),
                  icon: Icons.workspace_premium_rounded,
                ),
                const SizedBox(width: 8),
                _buildSummaryBadge(
                  label: context.tr('In Progress'),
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

          // Milestones & Career Stats Card for ALL Selected Sports (Cricket, Football, Tennis, etc.)
          if (activeSportFilter != 'all')
            _buildSportStatsCard(context, ref, activeSportFilter),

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
                          context.tr('Achievement Unlocked!'),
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
                    child: Text(
                      context.tr('CLAIM NOW'),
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
            context.tr('UNLOCKED ACHIEVEMENTS ({length})', {'length': '${unlockedList.length}'}),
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
                  context.tr('No unlocked achievements in this filter.'),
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
            context.tr('CAREER PROGRESS & GOALS ({length})', {'length': '${lockedList.length}'}),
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
                  context.tr('No active progress goals in this filter.'),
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
                            context.tr('ID: {uniqueReferenceId}', {'uniqueReferenceId': '${ach.uniqueReferenceId}'}),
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
                child: Text(context.tr('CLAIM'),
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
              Flexible(
                child: Text(
                  context.tr('Progress: {currentProgress} / {targetProgress} {progressUnit}', {'currentProgress': '${ach.currentProgress}', 'targetProgress': '${ach.targetProgress}', 'progressUnit': '${ach.progressUnit}'}),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.tr('🔥 Only {currentProgress} {progressUnit} away!', {'currentProgress': '${ach.targetProgress - ach.currentProgress}', 'progressUnit': '${ach.progressUnit}'}),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary.withAlpha(200),
                  ),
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
        title: Row(
          children: [
            Text('🎉', style: TextStyle(fontSize: 28)),
            SizedBox(width: 8),
            Text(ctx.tr('Achievement Unlocked!')),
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
                  Text(ctx.tr('Sport: {sportName}', {'sportName': '${ach.sportName}'}),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  if (ach.matchOrTournamentName != null)
                    Text(ctx.tr('Match: {matchOrTournamentName}', {'matchOrTournamentName': '${ach.matchOrTournamentName}'}),
                        style: const TextStyle(fontSize: 12)),
                  if (ach.relevantStats != null)
                    Text(ctx.tr('Stats: {relevantStats}', {'relevantStats': '${ach.relevantStats}'}),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.primary)),
                  Text(ctx.tr('Status: {label}', {'label': '${ach.verificationStatus.label}'}),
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
            child: Text(ctx.tr('Later')),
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
                      ctx.tr('✓ Claimed {title}! Verified badge added to profile.', {'title': '${ach.title}'})),
                  backgroundColor: const Color(0xFF16A34A),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(ctx.tr('CLAIM & VERIFY')),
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
                ctx.tr('PLAYXERA OFFICIAL VERIFIED RECORD'),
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
                  label: Text(ctx.tr('SHARE DIGITAL CERTIFICATE')),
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

  void _showAddAchievementModal(BuildContext context, WidgetRef ref, {String? defaultSportId}) {
    final activeFilter = ref.read(achievementSportFilterProvider);
    String initialSport = defaultSportId ?? (activeFilter != 'all' ? activeFilter : 'cricket');

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final tournamentController = TextEditingController();
    final statsController = TextEditingController();

    AchievementRarity selectedRarity = AchievementRarity.rare;
    bool isUnlocked = true;
    int targetProgress = 10;
    int currentProgress = 5;
    String progressUnit = 'Matches';
    String selectedSportId = initialSport;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);

            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.stars_rounded, color: AppColors.warning, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                context.tr('Add Sports Achievement'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),

                      // Select Game / Sport
                      Text(
                        context.tr('Select Sport / Game'),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _sportsCategories.where((c) => c.id != 'all').length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (context, index) {
                            final cat = _sportsCategories.where((c) => c.id != 'all').toList()[index];
                            final isSel = selectedSportId == cat.id;

                            return ChoiceChip(
                              showCheckmark: false,
                              avatar: Text(cat.icon, style: const TextStyle(fontSize: 12)),
                              label: Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                                  color: isSel ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              onSelected: (_) {
                                setModalState(() => selectedSportId = cat.id);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Achievement Title
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: context.tr('Achievement Title *'),
                          hintText: context.tr('e.g. Hat-trick, 100th Goal, Man of the Match'),
                          prefixIcon: const Icon(Icons.emoji_events_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Description
                      TextField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: context.tr('Description / Details *'),
                          hintText: context.tr('e.g. Scored 102* off 45 balls in League Finals'),
                          prefixIcon: const Icon(Icons.notes_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Match / Tournament Name
                      TextField(
                        controller: tournamentController,
                        decoration: InputDecoration(
                          labelText: context.tr('Tournament / Match Name (Optional)'),
                          hintText: context.tr('e.g. District Premier League 2026'),
                          prefixIcon: const Icon(Icons.military_tech_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Performance Stats
                      TextField(
                        controller: statsController,
                        decoration: InputDecoration(
                          labelText: context.tr('Key Performance Stats (Optional)'),
                          hintText: context.tr('e.g. 102 Runs, 8 Sixes or 5 Goals, 2 Assists'),
                          prefixIcon: const Icon(Icons.analytics_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Badge Rarity
                      Text(
                        context.tr('Badge Rarity Level'),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: AchievementRarity.values.map((rarity) {
                          final isSel = selectedRarity == rarity;
                          final color = _getRarityColor(rarity);

                          return ChoiceChip(
                            label: Text(
                              rarity.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSel ? Colors.white : color,
                              ),
                            ),
                            selected: isSel,
                            selectedColor: color,
                            backgroundColor: color.withAlpha(20),
                            onSelected: (_) {
                              setModalState(() => selectedRarity = rarity);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Unlocked vs In-Progress
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isUnlocked ? context.tr('Unlocked & Verified Badge') : context.tr('Career Goal (In Progress)'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                isUnlocked
                                    ? context.tr('Will show as earned verified badge')
                                    : context.tr('Will track progress towards goal'),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          Switch(
                            value: isUnlocked,
                            activeColor: AppColors.primary,
                            onChanged: (val) {
                              setModalState(() => isUnlocked = val);
                            },
                          ),
                        ],
                      ),

                      if (!isUnlocked) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.tr('Current Progress'),
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (val) => currentProgress = int.tryParse(val) ?? 0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.tr('Target Progress'),
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (val) => targetProgress = int.tryParse(val) ?? 10,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            final title = titleController.text.trim();
                            final desc = descriptionController.text.trim();

                            if (title.isEmpty || desc.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.tr('Please enter Title and Description')),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                              return;
                            }

                            final sportCat = _sportsCategories
                                .firstWhere((c) => c.id == selectedSportId, orElse: () => _sportsCategories[1]);

                            final newAch = Achievement(
                              id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                              userId: 'user_a',
                              title: title,
                              description: desc,
                              sportId: selectedSportId,
                              sportName: sportCat.label,
                              iconName: _getIconForSportId(selectedSportId),
                              rarity: selectedRarity,
                              category: AchievementCategory.sportSpecific,
                              verificationStatus: isUnlocked ? VerificationStatus.verified : VerificationStatus.unverified,
                              isClaimed: isUnlocked,
                              isLocked: !isUnlocked,
                              currentProgress: isUnlocked ? 100 : currentProgress,
                              targetProgress: isUnlocked ? 100 : targetProgress,
                              progressUnit: isUnlocked ? '' : progressUnit,
                              uniqueReferenceId: 'PX-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
                              matchOrTournamentName: tournamentController.text.trim().isNotEmpty
                                  ? tournamentController.text.trim()
                                  : null,
                              relevantStats: statsController.text.trim().isNotEmpty
                                  ? statsController.text.trim()
                                  : null,
                            );

                            final currentCustoms = ref.read(userCustomAchievementsProvider);
                            ref.read(userCustomAchievementsProvider.notifier).state = [
                              newAch,
                              ...currentCustoms,
                            ];

                            Navigator.of(ctx).pop();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('✓ Added new {label} achievement: "{title}"!', {'label': '${sportCat.label}', 'title': '$title'})),
                                backgroundColor: const Color(0xFF16A34A),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(context.tr('SAVE ACHIEVEMENT'), style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getIconForSportId(String sportId) {
    switch (sportId.toLowerCase()) {
      case 'cricket':
        return 'sports_cricket';
      case 'football':
        return 'sports_soccer';
      case 'tennis':
        return 'sports_tennis';
      case 'basketball':
        return 'sports_basketball';
      case 'volleyball':
        return 'sports_volleyball';
      case 'athletics':
        return 'directions_run';
      case 'combat':
        return 'sports_mma';
      default:
        return 'emoji_events';
    }
  }

  Widget _buildSportStatsCard(BuildContext context, WidgetRef ref, String sportId) {
    final theme = Theme.of(context);
    final customStatsMap = ref.watch(customSportStatsProvider);
    final sportStats = customStatsMap[sportId] ?? {};

    final cat = _sportsCategories.firstWhere((c) => c.id == sportId, orElse: () => (id: sportId, label: sportId, icon: '🏆'));

    List<({String label, String value, Color color})> statTiles = [];

    if (sportId == 'cricket') {
      statTiles = [
        (label: '100s', value: sportStats['100s'] ?? '2', color: const Color(0xFFD97706)),
        (label: '50s', value: sportStats['50s'] ?? '7', color: const Color(0xFF2563EB)),
        (label: 'Matches', value: sportStats['Matches'] ?? '22', color: AppColors.primary),
        (label: 'Runs', value: sportStats['Runs'] ?? '760', color: const Color(0xFF16A34A)),
        (label: 'Strike Rate', value: sportStats['Strike Rate'] ?? '142.8', color: const Color(0xFF9333EA)),
        (label: '6s (Sixes)', value: sportStats['6s (Sixes)'] ?? '38', color: const Color(0xFFEA580C)),
        (label: '4s (Fours)', value: sportStats['4s (Fours)'] ?? '64', color: const Color(0xFF0284C7)),
      ];
    } else if (sportId == 'football') {
      statTiles = [
        (label: 'Goals', value: sportStats['Goals'] ?? '15', color: const Color(0xFFD97706)),
        (label: 'Assists', value: sportStats['Assists'] ?? '9', color: const Color(0xFF2563EB)),
        (label: 'Matches', value: sportStats['Matches'] ?? '30', color: AppColors.primary),
        (label: 'Shots', value: sportStats['Shots'] ?? '42', color: const Color(0xFF16A34A)),
        (label: 'Clean Sheets', value: sportStats['Clean Sheets'] ?? '4', color: const Color(0xFF9333EA)),
        (label: 'Pass Acc %', value: sportStats['Pass Acc %'] ?? '88%', color: const Color(0xFF0284C7)),
      ];
    } else if (sportId == 'tennis' || sportId == 'badminton') {
      statTiles = [
        (label: 'Singles Wins', value: sportStats['Singles Wins'] ?? '18', color: const Color(0xFFD97706)),
        (label: 'Doubles Wins', value: sportStats['Doubles Wins'] ?? '12', color: const Color(0xFF2563EB)),
        (label: 'Matches', value: sportStats['Matches'] ?? '35', color: AppColors.primary),
        (label: 'Aces', value: sportStats['Aces'] ?? '64', color: const Color(0xFF16A34A)),
        (label: 'Win Rate', value: sportStats['Win Rate'] ?? '85%', color: const Color(0xFF9333EA)),
      ];
    } else if (sportId == 'basketball') {
      statTiles = [
        (label: 'Points', value: sportStats['Points'] ?? '180', color: const Color(0xFFD97706)),
        (label: 'Rebounds', value: sportStats['Rebounds'] ?? '45', color: const Color(0xFF2563EB)),
        (label: 'Assists', value: sportStats['Assists'] ?? '32', color: AppColors.primary),
        (label: 'Matches', value: sportStats['Matches'] ?? '20', color: const Color(0xFF16A34A)),
        (label: '3-Pointers', value: sportStats['3-Pointers'] ?? '28', color: const Color(0xFF9333EA)),
      ];
    } else {
      statTiles = [
        (label: 'Matches', value: sportStats['Matches'] ?? '16', color: AppColors.primary),
        (label: 'Wins', value: sportStats['Wins'] ?? '12', color: const Color(0xFF16A34A)),
        (label: 'Win Rate', value: sportStats['Win Rate'] ?? '75%', color: const Color(0xFF2563EB)),
        (label: 'Trophies', value: sportStats['Trophies'] ?? '4', color: const Color(0xFFD97706)),
        (label: 'Best Rank', value: sportStats['Best Rank'] ?? '#1', color: const Color(0xFF9333EA)),
      ];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withAlpha(60), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(cat.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    context.tr('{toUpperCase} MILESTONES & CAREER STATS', {'toUpperCase': '${cat.label.toUpperCase()}'}),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _showEditStatsModal(context, ref, sportId, cat.label, statTiles),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      Icon(Icons.edit_note_rounded, size: 16, color: AppColors.primary),
                      SizedBox(width: 2),
                      Text(
                        context.tr('Edit Stats'),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.8,
            children: statTiles.map((t) {
              return _buildStatTile(context, label: t.label, value: t.value, color: t.color);
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showEditStatsModal(
    BuildContext context,
    WidgetRef ref,
    String sportId,
    String sportName,
    List<({String label, String value, Color color})> statTiles,
  ) {
    final controllers = <String, TextEditingController>{};
    for (final t in statTiles) {
      controllers[t.label] = TextEditingController(text: t.value);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ctx.tr('Edit {sportName} Career Stats', {'sportName': '$sportName'}),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                ...statTiles.map((t) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: controllers[t.label],
                      decoration: InputDecoration(
                        labelText: t.label,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      final updated = <String, String>{};
                      controllers.forEach((k, v) {
                        updated[k] = v.text.trim();
                      });

                      final currentMap = Map<String, Map<String, String>>.from(
                        ref.read(customSportStatsProvider),
                      );
                      currentMap[sportId] = updated;
                      ref.read(customSportStatsProvider.notifier).state = currentMap;

                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('✓ {sportName} stats updated!', {'sportName': '$sportName'})),
                          backgroundColor: const Color(0xFF16A34A),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(ctx.tr('UPDATE STATS'), style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(BuildContext context,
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
              style: const TextStyle(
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

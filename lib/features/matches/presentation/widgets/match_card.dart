import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/sports_match.dart';
import '../../domain/entities/match_enums.dart';

class MatchCard extends StatelessWidget {
  final SportsMatch match;

  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCricket = match.sportName.toLowerCase().contains('cricket');
    final isLive = match.isLive;
    final isCompleted = match.isCompleted;
    final score = match.score;
    final cricketScore = score is CricketScore ? score : null;
    final isTeamABatting = isLive && isCricket && cricketScore?.currentInnings == 1;
    final isTeamBBatting = isLive && isCricket && cricketScore?.currentInnings == 2;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLive
              ? const Color(0xFFEF4444).withAlpha(120)
              : (isDark ? Colors.white.withAlpha(20) : const Color(0xFFE2E8F0)),
          width: isLive ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isLive
                ? const Color(0xFFEF4444).withAlpha(25)
                : Colors.black.withOpacity(isDark ? 0.25 : 0.04),
            blurRadius: isLive ? 10 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/match/${match.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row: Tournament / Match Format & Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withAlpha(15)
                                  : AppColors.primary.withAlpha(18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  match.tournamentName != null || match.matchType == MatchType.tournament
                                      ? Icons.emoji_events_rounded
                                      : isCricket
                                          ? Icons.sports_cricket_rounded
                                          : Icons.sports_rounded,
                                  size: 13,
                                  color: isDark ? Colors.white70 : AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    match.tournamentName != null && match.tournamentName!.isNotEmpty
                                        ? '${context.tr(match.sportName)} • ${match.tournamentName}'
                                        : '${context.tr(match.sportName)} • ${context.tr(match.matchType.label)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.white : AppColors.primary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Status Badge (Live with red dot, Upcoming, or Completed)
                    _buildStatusBadge(context, isLive, isCompleted, match.status.label),
                  ],
                ),
                const SizedBox(height: 14),

                // Matchup Section: Team A and Team B rows with scores
                _buildTeamRow(
                  context,
                  name: match.teamAName,
                  logo: match.teamALogo,
                  scoreSummary: match.score?.homeSummary,
                  isBatting: isTeamABatting,
                ),
                const SizedBox(height: 10),
                _buildTeamRow(
                  context,
                  name: match.teamBName,
                  logo: match.teamBLogo,
                  scoreSummary: match.score?.awaySummary,
                  isBatting: isTeamBBatting,
                ),

                // Match Status / Summary Note (if available)
                if (match.score != null &&
                    match.score!.matchStatusSummary.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isLive
                          ? const Color(0xFFFEF2F2)
                          : (isDark
                              ? Colors.white.withAlpha(10)
                              : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isLive
                            ? const Color(0xFFFCA5A5).withAlpha(120)
                            : (isDark
                                ? Colors.white.withAlpha(15)
                                : const Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isLive ? Icons.sensors_rounded : Icons.info_outline_rounded,
                          size: 13,
                          color: isLive
                              ? const Color(0xFFDC2626)
                              : AppColors.lightTextSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            match.score!.matchStatusSummary,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isLive
                                  ? const Color(0xFFB91C1C)
                                  : (isDark
                                      ? Colors.white70
                                      : const Color(0xFF334155)),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: isDark ? Colors.white.withAlpha(15) : const Color(0xFFF1F5F9),
                ),
                const SizedBox(height: 10),

                // Footer: Date & Time, Venue, and View action indicator
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${match.scheduledDate} • ${match.startTime}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.place_outlined,
                      size: 13,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextMuted,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        match.venueName,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: isDark ? Colors.white38 : AppColors.lightTextMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTeamRow(
    BuildContext context, {
    required String name,
    required String logo,
    String? scoreSummary,
    bool isBatting = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCricket = match.sportName.toLowerCase().contains('cricket');

    return Row(
      children: [
        // Team Circular Badge
        _buildTeamBadge(logo, name, isDark),
        const SizedBox(width: 10),

        // Team Name & Batting indicator
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isBatting ? FontWeight.w700 : FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.darkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isBatting) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withAlpha(25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    context.tr('batting'),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Score display
        if (scoreSummary != null && scoreSummary.isNotEmpty)
          Text(
            scoreSummary,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              letterSpacing: 0.2,
            ),
          )
        else
          Text(
            isCricket ? context.tr('yet_to_bat') : context.tr('Yet to start'),
            style: TextStyle(
              fontSize: 11.5,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
      ],
    );
  }

  Widget _buildTeamBadge(String logo, String name, bool isDark) {
    final isUrl = logo.startsWith('http://') || logo.startsWith('https://');

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        border: Border.all(
          color: isDark ? Colors.white.withAlpha(20) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: isUrl
          ? Image.network(
              logo,
              fit: BoxFit.cover,
              cacheWidth: 150,
              errorBuilder: (_, __, ___) => _buildFallbackInitial(name),
            )
          : (logo.isNotEmpty
              ? Text(
                  logo,
                  style: const TextStyle(fontSize: 18),
                )
              : _buildFallbackInitial(name)),
    );
  }

  Widget _buildFallbackInitial(String name) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'T';
    return Text(
      initial,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildStatusBadge(
      BuildContext context, bool isLive, bool isCompleted, String label) {
    if (isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFDC2626),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              context.tr('live').toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFFDC2626),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    } else if (isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          context.tr('completed'),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Text(
          context.tr('upcoming'),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2563EB),
          ),
        ),
      );
    }
  }
}

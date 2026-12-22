import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_enums.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentCard extends StatelessWidget {
  final Tournament tournament;

  const TournamentCard({super.key, required this.tournament});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push('/tournament/${tournament.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image & Badges
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: _buildBannerImage(),
              ),

              // Status Badge
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusBadgeColor(tournament.status),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tournament.status.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Sport Badge
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(160),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tournament.sportName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tournament Title
                Text(
                  tournament.name,
                  style: AppTypography.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.gapXs,

                // Organizer & Verification
                Row(
                  children: [
                    Text(
                      tournament.organizer.name,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.lightTextMuted,
                      ),
                    ),
                    if (tournament.organizer.isVerified) ...[
                      AppSpacing.gapXs,
                      const Icon(Icons.verified_rounded,
                          size: 14, color: AppColors.primary),
                    ],
                  ],
                ),
                AppSpacing.gapSm,

                // Details Row: Dates & Location & Team count
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: AppColors.lightTextMuted),
                    AppSpacing.gapXs,
                    Text(
                      '${tournament.startDate} – ${tournament.endDate}',
                      style: AppTypography.caption,
                    ),
                    const Spacer(),
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppColors.lightTextMuted),
                    AppSpacing.gapXs,
                    Text(
                      tournament.city,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
                AppSpacing.gapSm,

                // Footer Row: Prize pool / Entry fee
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('{currentRegisteredTeams}/{maxTeams} Teams', {'currentRegisteredTeams': '${tournament.currentRegisteredTeams}', 'maxTeams': '${tournament.maxTeams}'}),
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (tournament.prizePoolText.trim().isNotEmpty)
                      Text(
                        tournament.prizePoolText,
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orangeAccent,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerImage() {
    final rawUrl = tournament.coverImage.trim();

    if (rawUrl.isEmpty) {
      return Image.network(
        SportImageResolver.getSportImageUrl(tournament.sportName),
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 600,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    }

    if (rawUrl.startsWith('assets/')) {
      return Image.asset(
        rawUrl,
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.network(
          SportImageResolver.getSportImageUrl(tournament.sportName),
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
          cacheWidth: 600,
          errorBuilder: (_, __, ___) => _buildFallback(),
        ),
      );
    }

    final normalizedUrl = ImageUrlHelper.normalize(rawUrl);
    return Image.network(
      normalizedUrl,
      height: 120,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 600,
      errorBuilder: (_, __, ___) => Image.network(
        SportImageResolver.getSportImageUrl(tournament.sportName),
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 600,
        errorBuilder: (_, __, ___) => _buildFallback(),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      height: 120,
      color: AppColors.primary.withAlpha(40),
      child: const Center(
        child: Icon(Icons.emoji_events_rounded,
            size: 48, color: AppColors.primary),
      ),
    );
  }

  Color _getStatusBadgeColor(TournamentStatus status) {
    switch (status) {
      case TournamentStatus.registrationOpen:
        return AppColors.primary;
      case TournamentStatus.registrationClosed:
        return Colors.orange.shade800;
      case TournamentStatus.ongoing:
        return Colors.blue.shade700;
      case TournamentStatus.completed:
        return Colors.purple.shade700;
      case TournamentStatus.draft:
        return Colors.grey.shade700;
      case TournamentStatus.cancelled:
        return Colors.red.shade700;
    }
  }
}

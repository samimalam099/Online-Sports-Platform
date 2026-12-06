import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../domain/entities/tournament.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentDetailPage extends ConsumerStatefulWidget {
  final String tournamentId;

  const TournamentDetailPage({super.key, required this.tournamentId});

  @override
  ConsumerState<TournamentDetailPage> createState() =>
      _TournamentDetailPageState();
}

class _TournamentDetailPageState extends ConsumerState<TournamentDetailPage> {
  bool _isProcessingPayment = false;

  Widget _buildBannerImage(Tournament tourn) {
    final rawUrl = tourn.coverImage.trim();

    if (rawUrl.isEmpty) {
      return Image.network(
        SportImageResolver.getSportImageUrl(tourn.sportName),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    }

    if (rawUrl.startsWith('assets/')) {
      return Image.asset(
        rawUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.network(
          SportImageResolver.getSportImageUrl(tourn.sportName),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(),
        ),
      );
    }

    final normalizedUrl = ImageUrlHelper.normalize(rawUrl);
    return Image.network(
      normalizedUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Image.network(
        SportImageResolver.getSportImageUrl(tourn.sportName),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallback(),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      color: AppColors.primary.withAlpha(40),
      child: const Icon(Icons.emoji_events_rounded,
          size: 64, color: AppColors.primary),
    );
  }

  Future<void> _handleWalletPayment(String registrationId) async {
    setState(() => _isProcessingPayment = true);
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final res = await remoteDs.payEventFee(registrationId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                res['message']?.toString() ?? context.tr('Entry fee paid successfully via PlayXera Wallet!')),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        ref.invalidate(tournamentRegistrationsProvider(widget.tournamentId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Payment failed: {e}', {'e': '$e'})),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tournAsync = ref.watch(tournamentDetailsProvider(widget.tournamentId));
    final followedTournaments = ref.watch(followedTournamentsProvider);
    final isFollowed = followedTournaments.contains(widget.tournamentId);

    return tournAsync.when(
      data: (tourn) {
        if (tourn == null) {
          return Scaffold(
            appBar: AppBar(title: Text(context.tr('Tournament'))),
            body: Center(child: Text(context.tr('Tournament not found.'))),
          );
        }

        return DefaultTabController(
          length: 5,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        tourn.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      background: _buildBannerImage(tourn),
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                        tooltip: context.tr('Refresh details'),
                        onPressed: () {
                          ref.invalidate(tournamentDetailsProvider(widget.tournamentId));
                          ref.invalidate(tournamentRegistrationsProvider(widget.tournamentId));
                          ref.invalidate(approvedTeamsProvider(widget.tournamentId));
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          isFollowed
                              ? Icons.bookmark_added_rounded
                              : Icons.bookmark_border_rounded,
                          color: isFollowed ? AppColors.primary : Colors.white,
                        ),
                        onPressed: () {
                          ref
                              .read(followedTournamentsProvider.notifier)
                              .toggleFollow(widget.tournamentId);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isFollowed
                                  ? context.tr('Unfollowed tournament.')
                                  : context.tr('Following tournament announcements!')),
                            ),
                          );
                        },
                      ),
                    ],
                    bottom: TabBar(
                      isScrollable: true,
                      indicatorColor: AppColors.primary,
                      tabs: [
                        Tab(text: context.tr('Overview')),
                        Tab(text: context.tr('Teams')),
                        Tab(text: context.tr('Fixtures & Scores')),
                        Tab(text: context.tr('Points Table')),
                        Tab(text: context.tr('My Team & Wallet')),
                      ],
                    ),
                  ),
                ];
              },
              body: TabBarView(
                children: [
                  // Tab 1: Overview
                  _buildOverviewTab(context, theme, tourn),

                  // Tab 2: Officially Approved Teams
                  _buildApprovedTeamsTab(context, theme),

                  // Tab 3: Fixtures & Scores
                  _buildFixturesTab(context, theme),

                  // Tab 4: Points Table & Standings
                  _buildStandingsTab(context, theme),

                  // Tab 5: My Team Registration & Wallet Payment
                  _buildMyTeamTab(context, theme, tourn),
                ],
              ),
            ),
            bottomNavigationBar: Container(
              padding: AppSpacing.insetAllSm,
              color: theme.cardTheme.color,
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(
                          tourn.isRegistrationOpen
                              ? Icons.app_registration_rounded
                              : Icons.block_rounded,
                        ),
                        label: Text(
                          tourn.isRegistrationFull
                              ? context.tr('Registration Full')
                              : (!tourn.isRegistrationOpen
                                  ? 'Registration Closed'
                                  : 'Register Team'),
                        ),
                        onPressed: tourn.isRegistrationOpen
                            ? () {
                                context.push('/tournament/${widget.tournamentId}/register');
                              }
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.sports_soccer_rounded),
                        label: Text(context.tr('Live Scores')),
                        onPressed: () {
                          context.push('/tournament/${widget.tournamentId}/fixtures');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }

  Widget _buildOverviewTab(
      BuildContext context, ThemeData theme, dynamic tourn) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(tournamentDetailsProvider(widget.tournamentId));
        ref.invalidate(tournamentRegistrationsProvider(widget.tournamentId));
        ref.invalidate(approvedTeamsProvider(widget.tournamentId));
      },
      child: SingleChildScrollView(
      padding: AppSpacing.insetAllMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Organizer Banner
          Card(
            child: Padding(
              padding: AppSpacing.insetAllMd,
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(30),
                    child: Text(tourn.organizer.logo,
                        style: const TextStyle(fontSize: 20)),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              tourn.organizer.name,
                              style: AppTypography.h3,
                            ),
                            if (tourn.organizer.isVerified) ...[
                              AppSpacing.gapXs,
                              const Icon(Icons.verified_rounded,
                                  size: 16, color: AppColors.primary),
                            ],
                          ],
                        ),
                        Text(
                          context.tr('Organized {tournamentsOrganized} Tournaments', {'tournamentsOrganized': '${tourn.organizer.tournamentsOrganized}'}),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppSpacing.gapMd,

          Text(context.tr('About Tournament'), style: AppTypography.h2),
          AppSpacing.gapSm,
          Text(tourn.description, style: theme.textTheme.bodyMedium),
          AppSpacing.gapLg,

          Text(context.tr('Tournament Rules'), style: AppTypography.h2),
          AppSpacing.gapSm,
          Container(
            width: double.infinity,
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              tourn.rulesSummary.isNotEmpty
                  ? tourn.rulesSummary
                  : context.tr('Standard official tournament rules apply.'),
              style: theme.textTheme.bodyMedium,
            ),
          ),
          AppSpacing.gapLg,

          if (tourn.announcements.isNotEmpty) ...[
            Text(context.tr('Announcements'), style: AppTypography.h2),
            AppSpacing.gapSm,
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tourn.announcements.length,
              separatorBuilder: (_, __) => AppSpacing.gapSm,
              itemBuilder: (context, i) {
                final ann = tourn.announcements[i];
                return Card(
                  color: ann.priority == 'warning'
                      ? Colors.orange.withAlpha(20)
                      : null,
                  child: ListTile(
                    leading: Icon(
                      ann.priority == 'warning'
                          ? Icons.warning_amber_rounded
                          : Icons.campaign_rounded,
                      color: ann.priority == 'warning'
                          ? Colors.orange
                          : AppColors.primary,
                    ),
                    title: Text(ann.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(ann.message),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    ),
    );
  }

  Widget _buildApprovedTeamsTab(BuildContext context, ThemeData theme) {
    final teamsAsync = ref.watch(approvedTeamsProvider(widget.tournamentId));

    return teamsAsync.when(
      data: (teams) {
        if (teams.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.groups_outlined, size: 48, color: Colors.grey),
                AppSpacing.gapMd,
                Text(context.tr('No official approved teams yet.')),
                AppSpacing.gapSm,
                Text(context.tr('Organizer approval is required to appear here.'),
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: AppSpacing.insetAllMd,
          itemCount: teams.length,
          itemBuilder: (context, index) {
            final t = teams[index];
            final teamData = t['team'] is Map ? t['team'] as Map : {};
            final teamName = teamData['name']?.toString() ?? 'Team ${index + 1}';
            final logo = teamData['logo']?.toString() ?? '🛡️';
            final members = teamData['members'] is List ? teamData['members'] as List : [];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withAlpha(20),
                  child: Text(logo, style: const TextStyle(fontSize: 18)),
                ),
                title: Text(teamName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(context.tr('{length} Registered Players', {'length': '${members.length}'})),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.tr('APPROVED'),
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(context.tr('Error loading teams: {err}', {'err': '$err'}))),
    );
  }

  Widget _buildFixturesTab(BuildContext context, ThemeData theme) {
    final fixturesAsync =
        ref.watch(tournamentFixturesProvider(widget.tournamentId));

    return fixturesAsync.when(
      data: (matches) {
        if (matches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.table_chart_outlined, size: 48, color: Colors.grey),
                AppSpacing.gapMd,
                Text(context.tr('Fixtures have not been generated yet.')),
                AppSpacing.gapSm,
                ElevatedButton.icon(
                  onPressed: () => context.push('/tournament/${widget.tournamentId}/fixtures'),
                  icon: const Icon(Icons.sports_soccer_rounded),
                  label: Text(context.tr('View Match Center')),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: AppSpacing.insetAllMd,
          itemCount: matches.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.leaderboard_rounded, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('Points Table & Standings'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(context.tr('Check team rankings, points, and score records'), style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => DefaultTabController.of(context).animateTo(3),
                      child: Text(context.tr('View Table →'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
              );
            }
            final m = matches[index - 1];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(context.tr('{teamAName} vs {teamBName}', {'teamAName': '${m.teamAName}', 'teamBName': '${m.teamBName}'}),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${m.scheduledDate} ${m.startTime} • ${m.venueName}'),
                trailing: ElevatedButton(
                  onPressed: () => context.push('/matches/${m.id}/score'),
                  child: Text(context.tr('Score')),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
    );
  }

  Widget _buildStandingsTab(BuildContext context, ThemeData theme) {
    final standingsAsync =
        ref.watch(tournamentStandingsProvider(widget.tournamentId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(tournamentStandingsProvider(widget.tournamentId));
        ref.invalidate(pointsTableProvider(widget.tournamentId));
      },
      child: standingsAsync.when(
        data: (standings) {
          if (standings.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.leaderboard_outlined,
                          size: 56, color: Colors.grey),
                      AppSpacing.gapMd,
                      Text(context.tr('No Standings Available'), style: AppTypography.h3),
                      AppSpacing.gapSm,
                      Text(
                        context.tr('Points table will update as matches are scored and organizer updates standings.'),
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final isDark = theme.brightness == Brightness.dark;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.tr('Tournament Standings'), style: AppTypography.h3),
                    TextButton.icon(
                      onPressed: () {
                        ref.invalidate(tournamentStandingsProvider(widget.tournamentId));
                        ref.invalidate(pointsTableProvider(widget.tournamentId));
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(context.tr('Refresh'), style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                AppSpacing.gapSm,
                Table(
                  border: TableBorder.all(
                    color: isDark ? Colors.white.withAlpha(20) : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                  columnWidths: const {
                    0: FixedColumnWidth(30),
                    1: FlexColumnWidth(2.5),
                    2: FixedColumnWidth(28),
                    3: FixedColumnWidth(28),
                    4: FixedColumnWidth(28),
                    5: FixedColumnWidth(36),
                    6: FixedColumnWidth(38),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(isDark ? 40 : 20),
                      ),
                      children: [
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4), child: Text(context.tr('Team'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text('P', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text('W', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text('L', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text(context.tr('NRR'), textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                        Padding(padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Text(context.tr('PTS'), textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryGreen))),
                      ],
                    ),
                    ...standings.asMap().entries.map((entry) {
                      final rank = entry.key + 1;
                      final s = entry.value;
                      final nrrStr = s.netRunRate != null && s.netRunRate != 0.0
                          ? s.netRunRate!.toStringAsFixed(2)
                          : (s.scoreDifference != 0 ? (s.scoreDifference > 0 ? '+${s.scoreDifference}' : '${s.scoreDifference}') : '-');
                      return TableRow(
                        decoration: BoxDecoration(
                          color: rank == 1 ? AppColors.primary.withAlpha(isDark ? 20 : 8) : null,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                            child: Text(
                              '$rank',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: rank <= 3 ? FontWeight.bold : FontWeight.normal,
                                color: rank == 1 ? Colors.amber.shade700 : null,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            child: Row(
                              children: [
                                Text(s.teamLogo, style: const TextStyle(fontSize: 12)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    s.teamName,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: rank <= 3 ? FontWeight.bold : FontWeight.w500,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), child: Text('${s.played}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), child: Text('${s.won}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.green))),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), child: Text('${s.lost}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.red))),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), child: Text(nrrStr, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), child: Text('${s.points}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primaryGreen))),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.tr('Error loading standings: {err}', {'err': '$err'})),
              TextButton(
                onPressed: () => ref.invalidate(tournamentStandingsProvider(widget.tournamentId)),
                child: Text(context.tr('Retry')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyTeamTab(
      BuildContext context, ThemeData theme, dynamic tourn) {
    final regsAsync =
        ref.watch(tournamentRegistrationsProvider(widget.tournamentId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(tournamentDetailsProvider(widget.tournamentId));
        ref.invalidate(tournamentRegistrationsProvider(widget.tournamentId));
        ref.invalidate(approvedTeamsProvider(widget.tournamentId));
      },
      child: regsAsync.when(
      data: (regs) {
        if (regs.isEmpty) {
          final isRegOpen = tourn.isRegistrationOpen;
          final isFull = tourn.isRegistrationFull;

          return Center(
            child: Padding(
              padding: AppSpacing.insetAllLg,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isRegOpen ? Icons.shield_outlined : Icons.lock_outline_rounded,
                    size: 64,
                    color: isRegOpen ? AppColors.primary : Colors.grey,
                  ),
                  AppSpacing.gapMd,
                  Text(
                    isFull
                        ? context.tr('Registration Full')
                        : (!isRegOpen ? 'Registration Closed' : 'Register Your Team'),
                    style: AppTypography.h2,
                  ),
                  AppSpacing.gapSm,
                  Text(
                    isFull
                        ? context.tr('This tournament has reached its maximum capacity ({maxTeams} teams). No further registrations are accepted.', {'maxTeams': '${tourn.maxTeams}'})
                        : (!isRegOpen
                            ? 'Team registration for this tournament is currently closed.'
                            : 'As Captain, select registered PlayXera users, create your roster, and submit for Organizer Approval.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  AppSpacing.gapLg,
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRegOpen ? AppColors.primary : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                    ),
                    icon: Icon(isRegOpen ? Icons.group_add_rounded : Icons.block_rounded),
                    label: Text(
                      isFull
                          ? context.tr('Registration Full')
                          : (!isRegOpen
                              ? 'Registration Closed'
                              : 'Start Captain Team Registration'),
                    ),
                    onPressed: isRegOpen
                        ? () {
                            context.push('/tournament/${widget.tournamentId}/register');
                          }
                        : null,
                  ),
                ],
              ),
            ),
          );
        }

        // Show registrations list (for this user/team)
        return ListView.builder(
          padding: AppSpacing.insetAllMd,
          itemCount: regs.length,
          itemBuilder: (context, index) {
            final reg = regs[index];
            final status = (reg['status'] ?? 'PENDING').toString();
            final paymentStatus =
                (reg['paymentStatus'] ?? 'UNPAID').toString();
            final rejectionReason = reg['rejectionReason']?.toString();
            final regId = reg['id'].toString();
            final teamMap = reg['team'] is Map ? reg['team'] as Map : {};
            final teamName =
                teamMap['name']?.toString() ?? reg['teamName'] ?? 'Captain Team';

            Color statusColor = Colors.orange;
            if (status == 'APPROVED') statusColor = AppColors.primaryGreen;
            if (status == 'REJECTED') statusColor = Colors.red;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: statusColor.withAlpha(100), width: 1.5),
              ),
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded, color: AppColors.primary),
                        AppSpacing.gapSm,
                        Expanded(
                          child: Text(
                            teamName,
                            style: AppTypography.h3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status.replaceAll('_', ' '),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Rejection Reason Notice
                    if (status == 'REJECTED' && rejectionReason != null) ...[
                      Container(
                        padding: AppSpacing.insetAllSm,
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 20),
                            AppSpacing.gapSm,
                            Expanded(
                              child: Text(
                                context.tr('Rejection Reason: {rejectionReason}', {'rejectionReason': '$rejectionReason'}),
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,
                    ],

                    // Payment Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('Entry Fee'),
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                            Text('₹${tourn.entryFee}', style: AppTypography.h2),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: paymentStatus == 'PAID'
                                ? AppColors.primaryGreen.withAlpha(30)
                                : Colors.orange.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            context.tr('PAYMENT: {paymentStatus}', {'paymentStatus': '$paymentStatus'}),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: paymentStatus == 'PAID'
                                  ? AppColors.primaryGreen
                                  : Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (paymentStatus != 'PAID') ...[
                      AppSpacing.gapMd,
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          icon: _isProcessingPayment
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.account_balance_wallet_rounded),
                          label: Text(context.tr('Pay Entry Fee via PlayXera Wallet')),
                          onPressed: _isProcessingPayment
                              ? null
                              : () => _handleWalletPayment(regId),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
    ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/tournament_registration_price_calculator.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';

class TournamentRegistrationPage extends ConsumerStatefulWidget {
  final String tournamentId;

  const TournamentRegistrationPage({super.key, required this.tournamentId});

  @override
  ConsumerState<TournamentRegistrationPage> createState() =>
      _TournamentRegistrationPageState();
}

class _TournamentRegistrationPageState
    extends ConsumerState<TournamentRegistrationPage> {
  String? _selectedTeamId;

  @override
  Widget build(BuildContext context) {
    final tournAsync =
        ref.watch(tournamentDetailsProvider(widget.tournamentId));
    final teamsAsync = ref.watch(tournamentTeamsProvider(widget.tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Registration'),
      ),
      body: tournAsync.when(
        data: (tourn) {
          if (tourn == null) {
            return const Center(child: Text('Tournament not found.'));
          }

          final priceBreakdown =
              TournamentRegistrationPriceCalculator.calculateBreakdown(
            baseEntryFeeInPaise: tourn.entryFeeInPaise,
          );

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tournament Card Summary
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tourn.name, style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          '${tourn.sportName} • ${tourn.city}',
                          style: AppTypography.caption
                              .copyWith(color: AppColors.lightTextMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Registration Mode Selection
                Text('Registration Mode', style: AppTypography.h2),
                AppSpacing.gapSm,
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.group_work_rounded,
                          color: AppColors.primary),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tourn.allowedRegistrationType.label,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'This tournament requires full team entry.',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                // Team Dropdown Selection
                if (tourn.allowedRegistrationType == RegistrationType.team) ...[
                  Text('Select Participating Team', style: AppTypography.h2),
                  AppSpacing.gapSm,
                  teamsAsync.when(
                    data: (teams) {
                      return DropdownButtonFormField<String>(
                        value: _selectedTeamId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Choose your team',
                        ),
                        items: teams.map((t) {
                          return DropdownMenuItem(
                            value: t.id,
                            child: Text('${t.logo} ${t.name}'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedTeamId = val;
                          });
                        },
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) =>
                        const Text('Error loading teams for registration'),
                  ),
                  AppSpacing.gapLg,
                ],

                // Pricing Summary Box
                Text('Fee Breakdown', style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Entry Fee'),
                            Text(priceBreakdown.baseEntryFeeRupees),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Platform Fee (2%)'),
                            Text(priceBreakdown.platformFeeRupees),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('GST Tax (18%)'),
                            Text(priceBreakdown.taxRupees),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Amount',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              priceBreakdown.totalRupees,
                              style: AppTypography.h2.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Proceed Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: (_selectedTeamId != null ||
                            tourn.allowedRegistrationType ==
                                RegistrationType.individual)
                        ? () {
                            final queryParams =
                                '?teamId=${_selectedTeamId ?? ''}&type=${tourn.allowedRegistrationType.name}';
                            context.push(
                              '/tournament/${widget.tournamentId}/register/summary$queryParams',
                            );
                          }
                        : null,
                    child: const Text(
                      'Proceed to Checkout',
                      style: TextStyle(
                        color: AppColors.darkBackground,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/tournament_management_providers.dart';

class OrganizerTournamentDashboardPage extends ConsumerWidget {
  const OrganizerTournamentDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizerId = ref.watch(activeOrganizerIdProvider);
    const competitionId = 'tourn_1';

    final profileAsync = ref.watch(organizerProfileProvider(organizerId));
    final fixturesAsync = ref.watch(competitionFixturesProvider(competitionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Organizer Portal'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            profileAsync.when(
              data: (profile) {
                return Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              profile.organizationName,
                              style: AppTypography.heading3
                                  .copyWith(color: Colors.white),
                            ),
                            const Chip(
                              label: Text('VERIFIED ORGANIZER'),
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        AppSpacing.gapXs,
                        Text('Contact: ${profile.contact}',
                            style: AppTypography.caption
                                .copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading organizer profile: $err'),
            ),
            AppSpacing.gapLg,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tournament Fixtures', style: AppTypography.heading3),
                ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: const Text('Generate Fixtures'),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Deterministic Knockout Fixtures Generated Successfully!')),
                    );
                  },
                ),
              ],
            ),
            AppSpacing.gapSm,
            fixturesAsync.when(
              data: (fixtures) {
                return Column(
                  children: fixtures.map((f) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available_rounded,
                            color: AppColors.primary),
                        title: Text(
                            '${f.homeParticipantName} vs ${f.awayParticipantName}'),
                        subtitle: Text(
                            '${f.round} • Scheduled: ${f.scheduledAt.toString().split(" ")[0]}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_rounded),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Editing fixture ${f.id}')),
                            );
                          },
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading fixtures: $err'),
            ),
          ],
        ),
      ),
    );
  }
}

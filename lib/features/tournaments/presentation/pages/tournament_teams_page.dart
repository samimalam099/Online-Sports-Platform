import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../providers/tournament_providers.dart';

class TournamentTeamsPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentTeamsPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(tournamentTeamsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Teams'),
      ),
      body: teamsAsync.when(
        data: (teams) {
          if (teams.isEmpty) {
            return const Center(child: Text('No teams registered yet.'));
          }

          return ListView.separated(
            padding: AppSpacing.insetAllMd,
            itemCount: teams.length,
            separatorBuilder: (_, __) => AppSpacing.gapSm,
            itemBuilder: (context, index) {
              final team = teams[index];
              return Card(
                child: ListTile(
                  leading:
                      Text(team.logo, style: const TextStyle(fontSize: 28)),
                  title: Text(team.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Captain: ${team.captainName} • ${team.city}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/team/${team.id}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

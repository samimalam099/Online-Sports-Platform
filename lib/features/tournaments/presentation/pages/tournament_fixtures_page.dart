import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../matches/presentation/widgets/match_card.dart';
import '../providers/tournament_providers.dart';

class TournamentFixturesPage extends ConsumerWidget {
  final String tournamentId;

  const TournamentFixturesPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fixturesAsync = ref.watch(tournamentFixturesProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Fixtures'),
      ),
      body: fixturesAsync.when(
        data: (fixtures) {
          if (fixtures.isEmpty) {
            return const Center(child: Text('No fixtures scheduled yet.'));
          }

          return ListView.separated(
            padding: AppSpacing.insetAllMd,
            itemCount: fixtures.length,
            separatorBuilder: (_, __) => AppSpacing.gapMd,
            itemBuilder: (context, index) {
              return MatchCard(match: fixtures[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../presentation/providers/partner_providers.dart';

class AcademyPlayersPage extends ConsumerWidget {
  const AcademyPlayersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const academyId = 'acad_1';
    final membershipsAsync = ref.watch(academyMembershipsProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academy Players Roster'),
      ),
      body: membershipsAsync.when(
        data: (memberships) {
          if (memberships.isEmpty) {
            return const Center(child: Text('No enrolled academy players.'));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: memberships.length,
            itemBuilder: (context, index) {
              final m = memberships[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: Text(m.playerName.substring(0, 1).toUpperCase()),
                  ),
                  title: Text(m.playerName, style: AppTypography.h3),
                  subtitle: Text(
                      'Membership: ${m.membershipType} | Joined: ${m.joinedAt.toString().substring(0, 10)}',
                      style: AppTypography.caption),
                  trailing: Chip(
                    label: Text(m.status.name.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.green.shade100,
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading players: $err')),
      ),
    );
  }
}

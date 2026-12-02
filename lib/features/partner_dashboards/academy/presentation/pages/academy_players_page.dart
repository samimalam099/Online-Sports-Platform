import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../domain/entities/academy_membership.dart';
import '../../../presentation/providers/partner_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class AcademyPlayersPage extends ConsumerWidget {
  const AcademyPlayersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const academyId = 'acad_1';
    final membershipsAsync = ref.watch(academyMembershipsProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Academy Players & Roster')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMemberDialog(context, ref, academyId),
        icon: const Icon(Icons.person_add_rounded),
        label: Text(context.tr('Add to Roster')),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: membershipsAsync.when(
        data: (memberships) {
          if (memberships.isEmpty) {
            return Center(child: Text(context.tr('No enrolled academy players.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: memberships.length,
            itemBuilder: (context, index) {
              final m = memberships[index];
              final initial = m.playerName.isNotEmpty
                  ? m.playerName.substring(0, 1).toUpperCase()
                  : 'P';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple.withAlpha(30),
                    child: Text(initial,
                        style: const TextStyle(
                            color: Colors.purple, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(m.playerName, style: AppTypography.h3),
                  subtitle: Text(
                      context.tr('Membership: {membershipType} | Joined: {substring}', {'membershipType': '${m.membershipType}', 'substring': '${m.joinedAt.toString().substring(0, 10)}'}),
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
        error: (err, _) => Center(child: Text(context.tr('Error loading players: {err}', {'err': '$err'}))),
      ),
    );
  }

  void _showAddMemberDialog(
      BuildContext context, WidgetRef ref, String academyId) {
    final nameCtrl = TextEditingController();
    String memberType = 'Full Membership';

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (stCtx, setDlgState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.person_add_rounded, color: Colors.purple),
                  SizedBox(width: 8),
                  Text(context.tr('Add Player / Coach to Roster')),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: context.tr('Full Name *'),
                      hintText: context.tr('e.g. Rahul Sharma'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(context.tr('Membership Type / Role'),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButton<String>(
                    value: memberType,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(
                          value: 'Full Membership', child: Text(context.tr('Full Membership'))),
                      DropdownMenuItem(
                          value: 'Coach Roster', child: Text(context.tr('Coach / Trainer'))),
                      DropdownMenuItem(
                          value: 'Trialist', child: Text(context.tr('Trial / Guest Player'))),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDlgState(() => memberType = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(context.tr('Cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;

                    final newMember = AcademyMembership(
                      id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
                      academyId: academyId,
                      playerId: 'usr_${DateTime.now().millisecondsSinceEpoch}',
                      playerName: nameCtrl.text.trim(),
                      batchId: 'batch_1',
                      membershipType: memberType,
                      status: MembershipStatus.active,
                      joinedAt: DateTime.now(),
                    );

                    final ds = ref.read(partnerLocalDataSourceProvider);
                    await ds.addAcademyMembership(newMember);
                    ref.invalidate(academyMembershipsProvider(academyId));

                    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(context.tr('Add Member')),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

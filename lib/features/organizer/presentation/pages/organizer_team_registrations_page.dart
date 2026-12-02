import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/organizer_auth_providers.dart';
import '../providers/organizer_dashboard_provider.dart';

import '../../../../core/localization/app_localizations.dart';
final organizerRegistrationsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
  final authState = ref.watch(organizerAuthStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  final currentOrgId = (authState.organizer?.id != null && authState.organizer!.id.isNotEmpty)
      ? authState.organizer!.id
      : (currentUser?.id ?? '');
  return remoteDs.getOrganizerPendingRegistrations(
    organizerId: currentOrgId.isNotEmpty ? currentOrgId : null,
  );
});

class OrganizerTeamRegistrationsPage extends ConsumerStatefulWidget {
  const OrganizerTeamRegistrationsPage({super.key});

  @override
  ConsumerState<OrganizerTeamRegistrationsPage> createState() =>
      _OrganizerTeamRegistrationsPageState();
}

class _OrganizerTeamRegistrationsPageState
    extends ConsumerState<OrganizerTeamRegistrationsPage> {
  String _selectedStatus = 'PENDING';

  @override
  Widget build(BuildContext context) {
    final regsAsync = ref.watch(organizerRegistrationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Team Registrations & Approvals')),
      ),
      body: Column(
        children: [
          // Filter Bar
          Padding(
            padding: AppSpacing.insetAllSm,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('PENDING', 'Pending Approval'),
                  const SizedBox(width: 8),
                  _buildFilterChip('APPROVED', 'Approved'),
                  const SizedBox(width: 8),
                  _buildFilterChip('REJECTED', 'Rejected'),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: regsAsync.when(
              data: (allRegs) {
                final filtered = allRegs.where((r) {
                  final status = (r['status'] ?? 'PENDING').toString().toUpperCase();
                  return status == _selectedStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _selectedStatus == 'PENDING'
                                ? Icons.pending_actions_rounded
                                : _selectedStatus == 'APPROVED'
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.highlight_off_rounded,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.tr('No {selectedStatus} team registrations found.', {'selectedStatus': '$_selectedStatus'}),
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: AppSpacing.insetAllMd,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final regId = item['id'].toString();
                    final tourn = item['tournament'] is Map ? item['tournament'] as Map : {};
                    final team = item['team'] is Map ? item['team'] as Map : {};
                    final captain = team['organizer'] is Map ? team['organizer'] as Map : {};
                    final members = team['members'] is List ? team['members'] as List : [];
                    final status = (item['status'] ?? 'PENDING').toString();
                    final rejectionReason = item['rejectionReason']?.toString();

                    return Card(
                      child: Padding(
                        padding: AppSpacing.insetAllMd,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.primary.withAlpha(30),
                                  child: Text(
                                    team['logo'] ?? '🏏',
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        team['name'] ?? ctx.tr('Team Name'),
                                        style: AppTypography.h3,
                                      ),
                                      Text(
                                        'Event: ${tourn['name'] ?? 'Tournament'}',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _buildStatusBadge(status),
                                    const SizedBox(height: 4),
                                    _buildPaymentBadge(item['paymentStatus'], item['paymentAmount']),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 20),

                            // Captain Details
                            Row(
                              children: [
                                const Icon(Icons.person_outline_rounded,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text(
                                  'Captain: ${captain['name'] ?? 'Captain'} (${captain['mobile'] ?? captain['email'] ?? 'No contact'})',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            // Roster Summary & Full Player Roster
                            () {
                              final roster = item['rosterDetails'] is List
                                  ? (item['rosterDetails'] as List).whereType<Map>().toList()
                                  : [];
                              final displayList = roster.isNotEmpty
                                  ? roster
                                  : members.map((m) {
                                      final player = m is Map && m['player'] is Map ? m['player'] as Map : {};
                                      final user = player['user'] is Map ? player['user'] as Map : {};
                                      return {
                                        'name': user['name'] ?? player['name'] ?? 'Player',
                                        'contactNo': user['mobile'] ?? user['email'] ?? '-',
                                        'age': player['age'] ?? '-',
                                        'role': player['role'] ?? 'Player',
                                      };
                                    }).toList();
                              final totalCount = displayList.length;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.groups_rounded,
                                          size: 16, color: Colors.grey),
                                      const SizedBox(width: 6),
                                      Text(
                                        ctx.tr('Roster: {totalCount} Players Included', {'totalCount': '$totalCount'}),
                                        style: AppTypography.caption.copyWith(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  if (displayList.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withAlpha(10),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.primary
                                                .withAlpha(30)),
                                      ),
                                      child: Column(
                                        children: displayList.asMap().entries.map((entry) {
                                          final idx = entry.key;
                                          final p = entry.value is Map
                                              ? entry.value as Map
                                              : {};
                                          final name = p['name']?.toString() ??
                                              'Player ${idx + 1}';
                                          final phone =
                                              p['contactNo']?.toString() ?? '-';
                                          final age =
                                              p['age']?.toString() ?? '-';
                                          final role =
                                              p['role']?.toString() ?? 'Player';

                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              border: idx > 0
                                                  ? Border(
                                                      top: BorderSide(
                                                          color: Colors.grey
                                                              .withAlpha(30)))
                                                  : null,
                                            ),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 10,
                                                  backgroundColor: AppColors
                                                      .primary
                                                      .withAlpha(40),
                                                  child: Text(
                                                    '${idx + 1}',
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            AppColors.primary),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        name,
                                                        style: const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.bold),
                                                      ),
                                                      Text(
                                                        ctx.tr('Phone: {phone} • Age: {age}', {'phone': '$phone', 'age': '$age'}),
                                                        style: const TextStyle(
                                                            fontSize: 10,
                                                            color: Colors.grey),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: Text(
                                                    role,
                                                    style: const TextStyle(
                                                        fontSize: 9,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            }(),

                            if (rejectionReason != null && rejectionReason.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  ctx.tr('Rejection Reason: {rejectionReason}', {'rejectionReason': '$rejectionReason'}),
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.red),
                                ),
                              ),
                            ],

                            if (status == 'PENDING') ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(color: Colors.red),
                                      ),
                                      icon: const Icon(Icons.close_rounded, size: 16),
                                      label: Text(ctx.tr('Reject')),
                                      onPressed: () => _handleReject(
                                          tourn['id'].toString(), regId, team['name']),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryGreen,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.check_rounded, size: 16),
                                      label: Text(ctx.tr('Approve Team')),
                                      onPressed: () => _handleApprove(
                                          tourn['id'].toString(), regId, team['name']),
                                    ),
                                  ),
                                ],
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
              error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedStatus == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() {
            _selectedStatus = value;
          });
        }
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.orange;
    if (status == 'APPROVED') color = Colors.green;
    if (status == 'REJECTED') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildPaymentBadge(String? paymentStatus, dynamic amount) {
    final status = (paymentStatus ?? 'UNPAID').toUpperCase();
    final isPaid = status == 'PAID' || status == 'COMPLETED';
    final amt = (amount is num) ? amount.toDouble() : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isPaid ? Colors.green.shade50 : Colors.amber.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isPaid ? Colors.green.shade300 : Colors.amber.shade400),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.check_circle_rounded : Icons.pending_rounded,
            size: 10,
            color: isPaid ? Colors.green.shade800 : Colors.amber.shade900,
          ),
          const SizedBox(width: 3),
          Text(
            isPaid ? context.tr('PAID: ₹{toStringAsFixed}', {'toStringAsFixed': '${amt.toStringAsFixed(0)}'}) : (amt > 0 ? 'FEE: ₹${amt.toStringAsFixed(0)}' : 'FREE'),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: isPaid ? Colors.green.shade900 : Colors.amber.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleApprove(String tournamentId, String regId, String teamName) async {
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateRegistrationStatus(
        tournamentId: tournamentId,
        registrationId: regId,
        status: 'APPROVED',
      );
      ref.invalidate(organizerRegistrationsProvider);
      ref.invalidate(organizerDashboardDataProvider);
      ref.invalidate(tournamentsListProvider);
      if (tournamentId.isNotEmpty) {
        ref.invalidate(approvedTeamsProvider(tournamentId));
        ref.invalidate(tournamentDetailsProvider(tournamentId));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Team "{teamName}" APPROVED for event!', {'teamName': '$teamName'})),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to approve team: {e}', {'e': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleReject(String tournamentId, String regId, String teamName) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Reject Team "{teamName}"', {'teamName': '$teamName'})),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            labelText: ctx.tr('Reason for rejection'),
            hintText: ctx.tr('e.g., Ineligible players or incorrect squad count'),
          ),
        ),
        actions: [
          TextButton(
            child: Text(ctx.tr('Cancel')),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(ctx.tr('Reject Team')),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.updateRegistrationStatus(
        tournamentId: tournamentId,
        registrationId: regId,
        status: 'REJECTED',
        rejectionReason: reasonController.text.trim().isEmpty
            ? 'Does not meet tournament requirements'
            : reasonController.text.trim(),
      );
      ref.invalidate(organizerRegistrationsProvider);
      ref.invalidate(organizerDashboardDataProvider);
      ref.invalidate(tournamentsListProvider);
      if (tournamentId.isNotEmpty) {
        ref.invalidate(approvedTeamsProvider(tournamentId));
        ref.invalidate(tournamentDetailsProvider(tournamentId));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Team "{teamName}" REJECTED.', {'teamName': '$teamName'})),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to reject team: {e}', {'e': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

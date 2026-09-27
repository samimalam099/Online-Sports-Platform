import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/academy_management_providers.dart';
import '../providers/academy_providers.dart';
import '../providers/booking_providers.dart';
import '../providers/academy_system_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class MyMembershipPage extends ConsumerWidget {
  const MyMembershipPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? '';
    final membershipsAsync = ref.watch(playerMembershipsProvider(userId));

    Future<void> handleRefresh() async {
      ref.invalidate(playerMembershipsProvider(userId));
      ref.invalidate(myMembershipsProvider);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Academy Memberships'),
        actions: [
          IconButton(
            tooltip: 'Add Membership by Game',
            icon: const Icon(Icons.add_card_rounded),
            onPressed: () => _showAddMembershipModal(context, ref, userId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMembershipModal(context, ref, userId),
        icon: const Icon(Icons.sports_rounded),
        label: const Text('Add Game Membership'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: RefreshIndicator(
        onRefresh: handleRefresh,
        child: membershipsAsync.when(
          data: (memberships) {
            if (memberships.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.card_membership_outlined,
                              size: 72,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Active Academy Memberships',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Select a game or sport to enroll in an academy membership.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () => _showAddMembershipModal(context, ref, userId),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              label: const Text('Add Membership by Game'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: memberships.length,
              itemBuilder: (context, index) {
                final m = memberships[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                m.academyName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: m.isActive
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                m.status.name.toUpperCase(),
                                style: TextStyle(
                                  color: m.isActive
                                      ? Colors.green.shade800
                                      : Colors.red.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '🎮 Game / Sport: ${m.sportName}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Membership #: ${m.membershipNumber}',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        ),
                        Text(
                          'Batch: ${m.batchName} • Plan: ${m.planName}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        if (m.coachName != null) ...[
                          Text(
                            'Coach: ${m.coachName}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          'Valid: ${m.startDate.toString().split(" ")[0]} to ${m.endDate.toString().split(" ")[0]}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => context.push('/memberships/${m.id}/renew'),
                              icon: const Icon(Icons.autorenew_rounded, size: 18),
                              label: const Text('Renew Plan'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Leave Academy'),
                                    content: Text('Are you sure you want to leave ${m.academyName}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Leave', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  final repo = ref.read(academyMembershipRepoProvider);
                                  await repo.leaveAcademy(
                                    membershipId: m.id,
                                    reason: 'Player request',
                                  );
                                  ref.invalidate(playerMembershipsProvider(userId));
                                  ref.invalidate(myMembershipsProvider);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Left academy successfully.')),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.exit_to_app_rounded, size: 18, color: Colors.red),
                              label: const Text('Leave', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ),
    );
  }

  void _showAddMembershipModal(BuildContext context, WidgetRef ref, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _AddMembershipFormSheet(userId: userId);
      },
    );
  }
}

class _AddMembershipFormSheet extends ConsumerStatefulWidget {
  final String userId;
  const _AddMembershipFormSheet({required this.userId});

  @override
  ConsumerState<_AddMembershipFormSheet> createState() => _AddMembershipFormSheetState();
}

class _AddMembershipFormSheetState extends ConsumerState<_AddMembershipFormSheet> {
  final List<Map<String, String>> _games = [
    {'id': 'cricket', 'name': 'Cricket 🏏'},
    {'id': 'football', 'name': 'Football ⚽'},
    {'id': 'badminton', 'name': 'Badminton 🏸'},
    {'id': 'tennis', 'name': 'Tennis 🎾'},
    {'id': 'basketball', 'name': 'Basketball 🏀'},
    {'id': 'kabaddi', 'name': 'Kabaddi 🤼'},
    {'id': 'volleyball', 'name': 'Volleyball 🏐'},
    {'id': 'table_tennis', 'name': 'Table Tennis 🏓'},
    {'id': 'swimming', 'name': 'Swimming 🏊'},
    {'id': 'martial_arts', 'name': 'Martial Arts 🥋'},
  ];

  late String _selectedGameId;
  late String _selectedAcademyId;
  late String _selectedPlanId;
  late String _selectedBatchId;
  bool _isSubmitting = false;

  final List<Map<String, String>> _academies = [
    {'id': 'academy_101', 'name': 'Apex Sports Academy'},
    {'id': 'academy_102', 'name': 'National Cricket & Sports Center'},
    {'id': 'academy_103', 'name': 'Pro Athletic Training Grounds'},
    {'id': 'academy_104', 'name': 'City Champions Arena'},
  ];

  final List<Map<String, dynamic>> _plans = [
    {'id': 'plan_monthly', 'name': 'Monthly Pass', 'price': 2500},
    {'id': 'plan_quarterly', 'name': 'Quarterly Pass (15% Off)', 'price': 6500},
    {'id': 'plan_annual', 'name': 'Annual Pass (30% Off)', 'price': 22000},
  ];

  final List<Map<String, String>> _batches = [
    {'id': 'batch_101', 'name': 'Morning Junior Batch (06:00 AM - 07:30 AM)'},
    {'id': 'batch_102', 'name': 'Morning Pro Batch (07:30 AM - 09:00 AM)'},
    {'id': 'batch_103', 'name': 'Evening Advanced Batch (05:00 PM - 06:30 PM)'},
    {'id': 'batch_104', 'name': 'Night League Batch (07:00 PM - 08:30 PM)'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedGameId = _games.first['id']!;
    _selectedAcademyId = _academies.first['id']!;
    _selectedPlanId = _plans.first['id']!;
    _selectedBatchId = _batches.first['id']!;
  }

  Future<void> _submitJoin() async {
    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(academyMembershipRepoProvider);
      final remoteDs = ref.read(academyRemoteDataSourceProvider);

      // Attempt remote API join first
      await remoteDs.joinAcademy(
        academyId: _selectedAcademyId,
        sportId: _selectedGameId,
        fee: (_plans.firstWhere((p) => p['id'] == _selectedPlanId)['price'] as num).toDouble(),
        planName: _plans.firstWhere((p) => p['id'] == _selectedPlanId)['name'] as String,
      ).catchError((_) => <String, dynamic>{});

      // Execute repository join for local/domain state persistence
      await repo.joinAcademy(
        userId: widget.userId.isNotEmpty ? widget.userId : 'usr_101',
        academyId: _selectedAcademyId,
        sportId: _selectedGameId,
        batchId: _selectedBatchId,
        planId: _selectedPlanId,
        paymentMethod: 'UPI',
      );

      ref.invalidate(playerMembershipsProvider(widget.userId));
      ref.invalidate(myMembershipsProvider);

      if (mounted) {
        Navigator.pop(context);
        final gameName = _games.firstWhere((g) => g['id'] == _selectedGameId)['name']!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 Successfully joined Academy Membership for $gameName!'),
            backgroundColor: Colors.green.shade800,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Membership for Game',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // 1. Game / Sport Selection
            const Text(
              '1. Select Game / Sport',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _games.map((g) {
                final isSelected = _selectedGameId == g['id'];
                return ChoiceChip(
                  label: Text(g['name']!),
                  selected: isSelected,
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedGameId = g['id']!);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 2. Academy Selection
            const Text(
              '2. Select Academy',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedAcademyId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _academies.map((a) {
                return DropdownMenuItem(
                  value: a['id'],
                  child: Text(a['name']!),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedAcademyId = val);
              },
            ),
            const SizedBox(height: 16),

            // 3. Plan & Pricing Selection
            const Text(
              '3. Select Plan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Column(
              children: _plans.map((p) {
                return RadioListTile<String>(
                  title: Text('${p['name']} — ₹${p['price']}'),
                  value: p['id'] as String,
                  groupValue: _selectedPlanId,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPlanId = val);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            // 4. Batch Selection
            const Text(
              '4. Select Training Batch',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedBatchId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _batches.map((b) {
                return DropdownMenuItem(
                  value: b['id'],
                  child: Text(b['name']!, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedBatchId = val);
              },
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitJoin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'ACTIVATE GAME MEMBERSHIP',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

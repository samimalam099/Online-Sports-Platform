import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/admin_providers.dart';

class AdminUsersPage extends ConsumerStatefulWidget {
  const AdminUsersPage({super.key});

  @override
  ConsumerState<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends ConsumerState<AdminUsersPage> {
  final _searchController = TextEditingController();
  AccountStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(adminUsersNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search user by name or email...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (val) {
                      ref.read(adminUsersNotifierProvider.notifier).loadUsers(
                            query: val,
                            status: _selectedStatus,
                          );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<AccountStatus?>(
                  value: _selectedStatus,
                  hint: const Text('All Statuses'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All Statuses')),
                    DropdownMenuItem(
                        value: AccountStatus.active, child: Text('Active')),
                    DropdownMenuItem(
                        value: AccountStatus.suspended,
                        child: Text('Suspended')),
                    DropdownMenuItem(
                        value: AccountStatus.deactivated,
                        child: Text('Deactivated')),
                  ],
                  onChanged: (status) {
                    setState(() => _selectedStatus = status);
                    ref.read(adminUsersNotifierProvider.notifier).loadUsers(
                          query: _searchController.text,
                          status: status,
                        );
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: usersAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return const Center(
                      child: Text('No users match search criteria.'));
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: user.status == AccountStatus.active
                              ? Colors.green.withAlpha(20)
                              : Colors.red.withAlpha(20),
                          child: Icon(
                            user.status == AccountStatus.active
                                ? Icons.person_rounded
                                : Icons.person_off_rounded,
                            color: user.status == AccountStatus.active
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        title: Text(user.name, style: AppTypography.h3),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.email, style: AppTypography.caption),
                            Text(
                                'Roles: ${user.roles.map((r) => r.name).join(", ")}',
                                style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(
                                user.status.name.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor:
                                  user.status == AccountStatus.active
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                            ),
                            IconButton(
                              icon: const Icon(Icons.more_vert_rounded),
                              onPressed: () =>
                                  _showUserActionModal(context, user),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading users: $err')),
            ),
          ),
        ],
      ),
    );
  }

  void _showUserActionModal(BuildContext context, AdminUser targetUser) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text('Manage ${targetUser.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current Status: ${targetUser.status.name.toUpperCase()}'),
              AppSpacing.gapMd,
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reason for action *',
                  hintText: 'Enter justification for audit log...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900, foregroundColor: Colors.white),
              icon: const Icon(Icons.delete_forever_rounded, size: 16),
              label: const Text('Delete Player / User'),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (confirmCtx) => AlertDialog(
                    title: Text('Delete ${targetUser.name}?'),
                    content: const Text('Are you sure you want to permanently delete this user account from the backend? This action cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(confirmCtx, false), child: const Text('Cancel')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () => Navigator.pop(confirmCtx, true),
                        child: const Text('Permanently Delete', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(adminUsersNotifierProvider.notifier).deleteUser(targetUser.id);
                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('User ${targetUser.name} deleted successfully.')),
                    );
                  }
                }
              },
            ),
            if (targetUser.status == AccountStatus.active)
              ElevatedButton(
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                onPressed: () async {
                  if (reasonController.text.trim().isEmpty) return;
                  await ref
                      .read(adminUsersNotifierProvider.notifier)
                      .updateUserStatus(
                        targetUserId: targetUser.id,
                        newStatus: AccountStatus.suspended,
                        reason: reasonController.text.trim(),
                        performedBy: 'usr_admin_1',
                      );
                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                },
                child: const Text('Suspend Account'),
              )
            else
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  if (reasonController.text.trim().isEmpty) return;
                  await ref
                      .read(adminUsersNotifierProvider.notifier)
                      .updateUserStatus(
                        targetUserId: targetUser.id,
                        newStatus: AccountStatus.active,
                        reason: reasonController.text.trim(),
                        performedBy: 'usr_admin_1',
                      );
                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                },
                child: const Text('Reactivate Account'),
              ),
          ],
        );
      },
    );
  }
}

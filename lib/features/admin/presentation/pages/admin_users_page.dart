import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/admin_providers.dart';

import '../../../../core/localization/app_localizations.dart';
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
        title: Text(context.tr('User Management')),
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
                      hintText: context.tr('Search user by name or email...'),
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
                  hint: Text(context.tr('All Statuses')),
                  items: [
                    DropdownMenuItem(value: null, child: Text(context.tr('All Statuses'))),
                    DropdownMenuItem(
                        value: AccountStatus.active, child: Text(context.tr('Active'))),
                    DropdownMenuItem(
                        value: AccountStatus.suspended,
                        child: Text(context.tr('Suspended'))),
                    DropdownMenuItem(
                        value: AccountStatus.deactivated,
                        child: Text(context.tr('Deactivated'))),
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
                  return Center(
                      child: Text(context.tr('No users match search criteria.')));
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
                  Center(child: Text(context.tr('Error loading users: {err}', {'err': '$err'}))),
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
          title: Text(context.tr('Manage {name}', {'name': '${targetUser.name}'})),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('Current Status: {toUpperCase}', {'toUpperCase': '${targetUser.status.name.toUpperCase()}'})),
              AppSpacing.gapMd,
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.tr('Reason for action *'),
                  hintText: context.tr('Enter justification for audit log...'),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(context.tr('Cancel')),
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
                child: Text(context.tr('Suspend Account')),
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
                child: Text(context.tr('Reactivate Account')),
              ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/entities/player_profile_entity.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/widgets/role_switcher_dialog.dart';

class PlayerProfilePage extends ConsumerWidget {
  const PlayerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Player Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Not logged in'),
              AppSpacing.gapMd,
              AppButton(
                text: 'Log In',
                onPressed: () =>
                    ref.read(authNotifierProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Sports Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header Card
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primary.withAlpha(40),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name.isEmpty ? 'User Profile' : user.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (user.city != null && user.city!.isNotEmpty) ...[
                          AppSpacing.gapXs,
                          Text(
                            '${user.city}${user.state != null && user.state!.isNotEmpty ? ', ${user.state}' : ''}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        AppSpacing.gapXs,
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            'Active Context: ${activeRole?.displayName ?? "Player"}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.primary.withAlpha(20),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,

            // Role Switcher Button
            if (user.roles.length > 1) ...[
              AppButton(
                width: double.infinity,
                text:
                    'Switch Role Context (${user.roles.length} Roles Assigned)',
                variant: AppButtonVariant.outlined,
                prefixIcon: const Icon(Icons.swap_horiz_rounded),
                onPressed: () => RoleSwitcherDialog.show(context),
              ),
              AppSpacing.gapLg,
            ],

            // Player Profile Details Card
            Text('Player Stats & Skill Level',
                style: theme.textTheme.titleMedium),
            AppSpacing.gapMd,

            AppCard(
              child: Column(
                children: [
                  _buildDetailRow(
                    context,
                    label: 'Player ID',
                    value: user.playerProfile?.playerId ?? user.id,
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: 'Skill Level',
                    value: user.playerProfile?.skillLevel.displayName ??
                        SkillLevel.beginner.displayName,
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: 'Preferred Sports',
                    value: user.playerProfile?.preferredSports.isNotEmpty == true
                        ? user.playerProfile!.preferredSports.join(', ')
                        : 'Not specified',
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: 'Joined Date',
                    value:
                        '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                  ),
                ],
              ),
            ),

            AppSpacing.gapXl,

            AppButton(
              width: double.infinity,
              text: 'Sign Out',
              variant: AppButtonVariant.outlined,
              prefixIcon:
                  const Icon(Icons.logout_rounded, color: AppColors.error),
              onPressed: () =>
                  ref.read(authNotifierProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context,
      {required String label, required String value}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

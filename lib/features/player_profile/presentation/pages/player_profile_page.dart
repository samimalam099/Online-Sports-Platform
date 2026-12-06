import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/sport_positions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/entities/player_profile_entity.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/widgets/role_switcher_dialog.dart';
import '../../../payments/presentation/providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerProfilePage extends ConsumerWidget {
  const PlayerProfilePage({super.key});

  void _showEditSportPositionDialog(
      BuildContext context, WidgetRef ref, String initialSport, String? initialPosition) {
    String selectedSport = initialSport.isNotEmpty ? initialSport : 'Cricket';
    List<String> availablePositions = SportPositions.getPositionsForSport(selectedSport);
    String selectedPosition = (initialPosition != null && availablePositions.contains(initialPosition))
        ? initialPosition
        : availablePositions.first;

    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(Icons.sports_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(context.tr('Edit Sport & Position'),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Select Primary Sport:'),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: SportPositions.allSports
                            .any((s) => s.sportName == selectedSport)
                        ? selectedSport
                        : 'Cricket',
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: SportPositions.allSports.map((s) {
                      return DropdownMenuItem(
                        value: s.sportName,
                        child: Text('${s.sportIcon} ${s.sportName}'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDlgState(() {
                          selectedSport = val;
                          availablePositions = SportPositions.getPositionsForSport(selectedSport);
                          selectedPosition = availablePositions.first;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(context.tr('Select Playing Position:'),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: availablePositions.contains(selectedPosition)
                        ? selectedPosition
                        : availablePositions.first,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: availablePositions.map((pos) {
                      return DropdownMenuItem(
                        value: pos,
                        child: Text(
                          pos,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDlgState(() => selectedPosition = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dlgCtx),
                  child: Text(context.tr('Cancel')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: isSaving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded, size: 16),
                  label: Text(isSaving ? context.tr('Saving...') : context.tr('Save Profile')),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDlgState(() => isSaving = true);
                          final success = await ref
                              .read(authNotifierProvider.notifier)
                              .updateSportProfile(
                                preferredSport: selectedSport,
                                primaryPosition: selectedPosition,
                              );
                          if (context.mounted) {
                            Navigator.pop(dlgCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success
                                    ? context.tr('✅ Sport Profile updated: {selectedSport} ({selectedPosition})', {'selectedSport': '$selectedSport', 'selectedPosition': '$selectedPosition'})
                                    : context.tr('❌ Failed to update sport profile.')),
                                backgroundColor:
                                    success ? Colors.green : Colors.red,
                              ),
                            );
                          }
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Player Profile'))),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.tr('Not logged in')),
              AppSpacing.gapMd,
              AppButton(
                text: context.tr('Log In'),
                onPressed: () =>
                    ref.read(authNotifierProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      );
    }

    final prefSportsList = user.playerProfile?.preferredSports;
    final currentSport = (prefSportsList != null && prefSportsList.isNotEmpty)
        ? prefSportsList.first
        : 'Cricket';
    final currentPosition = user.playerProfile?.primaryPosition ?? 'Not set';
    final sportIcon = SportPositions.getSportIcon(currentSport);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Sports Profile')),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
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
                          user.name.isEmpty ? context.tr('User Profile') : user.name,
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
                    context.tr('Switch Role Context ({length} Roles Assigned)', {'length': '${user.roles.length}'}),
                variant: AppButtonVariant.outlined,
                prefixIcon: const Icon(Icons.swap_horiz_rounded),
                onPressed: () => RoleSwitcherDialog.show(context),
              ),
              AppSpacing.gapLg,
            ],

            // Playxera Wallet Card
            Consumer(
              builder: (context, ref, _) {
                final walletAsync = ref.watch(userWalletProvider);
                return AppCard(
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.wallet),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                          AppSpacing.gapMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Playxera Wallet'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                walletAsync.when(
                                  data: (w) => Text(
                                    context.tr('Available: ₹{toStringAsFixed}', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}'}),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGreen,
                                      fontSize: 14,
                                    ),
                                  ),
                                  loading: () => Text(context.tr('Loading balance...')),
                                  error: (_, __) =>
                                      Text(context.tr('Tap to view wallet')),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => context.push(AppRoutes.wallet),
                            child: Text(context.tr('Open Wallet'),
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            AppSpacing.gapLg,

            // Player Profile Details Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Player Stats & Skill Level'),
                    style: theme.textTheme.titleMedium),
                TextButton.icon(
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: Text(context.tr('Edit Sport & Position')),
                  onPressed: () => _showEditSportPositionDialog(
                      context, ref, currentSport, currentPosition),
                ),
              ],
            ),
            AppSpacing.gapSm,

            AppCard(
              child: Column(
                children: [
                  _buildDetailRow(
                    context,
                    label: context.tr('Player ID'),
                    value: user.playerProfile?.playerId ?? user.id,
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: context.tr('Skill Level'),
                    value: user.playerProfile?.skillLevel.displayName ??
                        SkillLevel.beginner.displayName,
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: context.tr('Primary Sport'),
                    value: '$sportIcon $currentSport',
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: context.tr('Playing Position'),
                    value: currentPosition,
                  ),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    label: context.tr('Joined Date'),
                    value:
                        '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                  ),
                ],
              ),
            ),

            AppSpacing.gapXl,

            AppButton(
              width: double.infinity,
              text: context.tr('Sign Out'),
              variant: AppButtonVariant.outlined,
              prefixIcon:
                  const Icon(Icons.logout_rounded, color: AppColors.error),
              onPressed: () async {
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) {
                  context.go(AppRoutes.login);
                }
              },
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class RoleSwitcherDialog extends ConsumerWidget {
  const RoleSwitcherDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const RoleSwitcherDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      child: Padding(
        padding: AppSpacing.insetAllLg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Switch Active Role'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            AppSpacing.gapSm,
            Text(
              context.tr('Your account has {length} roles assigned. Switch active context:', {'length': '${user.roles.length}'}),
              style: theme.textTheme.bodyMedium,
            ),
            AppSpacing.gapMd,
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: user.roles.length,
              separatorBuilder: (_, __) => AppSpacing.gapSm,
              itemBuilder: (context, index) {
                final role = user.roles[index];
                final isCurrent = role == activeRole;

                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color:
                          isCurrent ? AppColors.primary : AppColors.darkBorder,
                      width: isCurrent ? 2 : 1,
                    ),
                  ),
                  tileColor: isCurrent ? AppColors.primary.withAlpha(20) : null,
                  leading: Icon(
                    isCurrent
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color:
                        isCurrent ? AppColors.primary : AppColors.darkTextMuted,
                  ),
                  title: Text(
                    context.tr(role.displayName),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight:
                          isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent ? AppColors.primary : null,
                    ),
                  ),
                  subtitle: Text(context.tr(role.description),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    ref
                        .read(authNotifierProvider.notifier)
                        .switchActiveRole(role);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
            AppSpacing.gapMd,
          ],
        ),
      ),
    );
  }
}

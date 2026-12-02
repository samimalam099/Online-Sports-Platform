import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../admin/presentation/providers/admin_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PermissionGuard extends ConsumerWidget {
  final String requiredPermission;
  final Widget child;

  const PermissionGuard({
    super.key,
    required this.requiredPermission,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAdminAsync = ref.watch(currentAdminUserProvider);
    final authService = ref.watch(authorizationServiceProvider);

    return currentAdminAsync.when(
      data: (user) {
        if (authService.hasPermission(user, requiredPermission)) {
          return child;
        }

        return Center(
          child: Padding(
            padding: AppSpacing.insetAllLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_rounded, size: 64, color: Colors.red),
                AppSpacing.gapMd,
                Text(context.tr('Access Denied'), style: AppTypography.h1),
                AppSpacing.gapXs,
                Text(
                  context.tr('Your current partner role does not possess the required permission: "{requiredPermission}".', {'requiredPermission': '$requiredPermission'}),
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: AppSpacing.insetAllLg,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security_rounded, size: 64, color: Colors.red),
              AppSpacing.gapMd,
              Text(context.tr('Access Verification Failed'), style: AppTypography.h1),
              AppSpacing.gapXs,
              Text(
                context.tr('Could not verify user permissions. Access strictly denied.'),
                style: AppTypography.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/partner_providers.dart';

class WorkspaceSelectionPage extends ConsumerWidget {
  const WorkspaceSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final roles = user?.roles ?? const <UserRole>[];
    final isAdmin = roles.contains(UserRole.admin) || user?.activeRole == UserRole.admin;
    final hasRole = (UserRole r) => isAdmin || roles.contains(r) || user?.activeRole == r;

    final tiles = <Widget>[
      if (hasRole(UserRole.player) || hasRole(UserRole.captain) || roles.isEmpty)
        _buildWorkspaceTile(
          context: context,
          ref: ref,
          title: context.tr('Player App'),
          subtitle: context.tr(
              'Discover events, book grounds, manage academies, and view tournaments'),
          icon: Icons.sports_soccer_rounded,
          color: Colors.blue,
          role: 'player',
          route: AppRoutes.home,
        ),
      if (hasRole(UserRole.groundOwner) || hasRole(UserRole.academyOwner))
        _buildWorkspaceTile(
          context: context,
          ref: ref,
          title: context.tr('Ground & Academies Owner Hub'),
          subtitle: context.tr(
              'Manage sports grounds, turfs, academies, training batches, and memberships'),
          icon: Icons.business_center_rounded,
          color: Colors.purple,
          role: 'businessOwner',
          route: AppRoutes.groundOwnerDashboard,
        ),
      if (hasRole(UserRole.coach))
        _buildWorkspaceTile(
          context: context,
          ref: ref,
          title: context.tr('Coach Workspace'),
          subtitle: context.tr(
              'Manage coaching availability, trainee sessions, and track earnings'),
          icon: Icons.sports_rounded,
          color: Colors.deepOrange,
          role: 'coach',
          route: AppRoutes.coachDashboard,
        ),
      if (hasRole(UserRole.organizer))
        _buildWorkspaceTile(
          context: context,
          ref: ref,
          title: context.tr('Tournament Organizer'),
          subtitle: context.tr(
              'Create tournaments, configure fixtures, live score, and manage teams'),
          icon: Icons.emoji_events_rounded,
          color: Colors.amber.shade800,
          role: 'organizer',
          route: AppRoutes.organizerDashboard,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(
          fallbackRoute: user != null ? defaultRouteForRole(user.activeRole) : AppRoutes.home,
        ),
        title: Text(context.tr('Choose Workspace')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Select Active Operating Workspace'), style: AppTypography.h1),
            AppSpacing.gapXs,
            Text(
              context.tr('Choose which workspace you want to operate in.'),
              style: AppTypography.bodyMedium,
            ),
            AppSpacing.gapLg,
            ...tiles,
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspaceTile({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String role,
    required String route,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(20),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTypography.h3),
        subtitle: Text(subtitle, style: AppTypography.caption),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () {
          ref.read(activeWorkspaceRoleProvider.notifier).state = role;
          context.go(route);
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../providers/partner_providers.dart';

class WorkspaceSelectionPage extends ConsumerWidget {
  const WorkspaceSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.home),
        title: const Text('Choose Workspace'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Active Operating Workspace', style: AppTypography.h1),
            AppSpacing.gapXs,
            Text(
              'Your account holds partner operational roles. Choose which workspace you want to operate in today.',
              style: AppTypography.bodyMedium,
            ),
            AppSpacing.gapLg,
            _buildWorkspaceTile(
              context: context,
              ref: ref,
              title: 'Player App',
              subtitle:
                  'Discover events, book grounds, manage academies, and view tournaments',
              icon: Icons.sports_soccer_rounded,
              color: Colors.blue,
              role: 'player',
              route: AppRoutes.home,
            ),
            _buildWorkspaceTile(
              context: context,
              ref: ref,
              title: 'Ground Owner & Turf Hub',
              subtitle:
                  'Register venues, manage slots, view bookings, and request verification',
              icon: Icons.stadium_rounded,
              color: Colors.green,
              role: 'groundOwner',
              route: AppRoutes.groundOwnerDashboard,
            ),
            _buildWorkspaceTile(
              context: context,
              ref: ref,
              title: 'Academy Owner / Manager',
              subtitle:
                  'Manage academy batches, track student attendance, and monitor memberships',
              icon: Icons.school_rounded,
              color: Colors.purple,
              role: 'academyOwner',
              route: AppRoutes.academyDashboard,
            ),
            _buildWorkspaceTile(
              context: context,
              ref: ref,
              title: 'Coach Workspace',
              subtitle:
                  'Manage coaching availability, trainee sessions, and track earnings',
              icon: Icons.sports_rounded,
              color: Colors.deepOrange,
              role: 'coach',
              route: AppRoutes.coachDashboard,
            ),
            _buildWorkspaceTile(
              context: context,
              ref: ref,
              title: 'Tournament Organizer',
              subtitle:
                  'Create tournaments, configure fixtures, live score, and manage teams',
              icon: Icons.emoji_events_rounded,
              color: Colors.amber.shade800,
              role: 'organizer',
              route: AppRoutes.organizerDashboard,
            ),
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

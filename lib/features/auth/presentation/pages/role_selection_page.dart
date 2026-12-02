import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/role_card_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class RoleSelectionPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? profileData;

  const RoleSelectionPage({super.key, this.profileData});

  @override
  ConsumerState<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends ConsumerState<RoleSelectionPage> {
  final Set<UserRole> _selectedRoles = {UserRole.player};

  static const List<UserRole> _selectableRoles = [
    UserRole.player,
    UserRole.academyOwner,
    UserRole.groundOwner,
    UserRole.organizer,
    UserRole.seller,
  ];

  void _toggleRole(UserRole role) {
    setState(() {
      if (role == UserRole.organizer) {
        // Organizer is an exclusive single-select role. Clear all other roles.
        final hadOtherRoles = _selectedRoles.any((r) => r != UserRole.organizer);
        _selectedRoles.clear();
        _selectedRoles.add(UserRole.organizer);
        if (hadOtherRoles && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('Tournament Organizer is an exclusive role. Other roles were deselected.')),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Selecting any non-organizer role automatically removes Organizer if present.
        final hadOrganizer = _selectedRoles.contains(UserRole.organizer);
        if (hadOrganizer) {
          _selectedRoles.remove(UserRole.organizer);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.tr('Switched to Multi-Role mode. Organizer role deselected.')),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }

        if (_selectedRoles.contains(role)) {
          if (_selectedRoles.length > 1) {
            _selectedRoles.remove(role);
          }
        } else {
          _selectedRoles.add(role);
        }

        if (_selectedRoles.isEmpty) {
          _selectedRoles.add(UserRole.player);
        }
      }
    });
  }

  Future<void> _handleComplete() async {
    final profile = widget.profileData ?? {};
    final name = profile['name'] as String? ?? 'Sports Platform User';
    final city = profile['city'] as String? ?? 'Bengaluru';
    final state = profile['state'] as String? ?? 'Karnataka';
    final sports = (profile['sports'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList();

    final success =
        await ref.read(authNotifierProvider.notifier).completeProfile(
              name: name,
              city: city,
              stateName: state,
              roles: _selectedRoles.toList(),
              preferredSports: sports,
            );

    if (success && mounted) {
      final authState = ref.read(authNotifierProvider);
      if (authState is Authenticated) {
        switch (authState.activeRole) {
          case UserRole.organizer:
            context.go(AppRoutes.organizerDashboard);
            break;
          case UserRole.coach:
            context.go(AppRoutes.home);
            break;
          case UserRole.academyOwner:
            context.go(AppRoutes.academyOwnerDashboard);
            break;
          case UserRole.groundOwner:
            context.go(AppRoutes.groundOwnerDashboard);
            break;
          case UserRole.seller:
            context.go(AppRoutes.sellerDashboard);
            break;
          default:
            context.go(AppRoutes.home);
        }
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is Authenticating;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Select Roles')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('How will you use Sports Platform?'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.gapXs,
              Text(
                context.tr('Select your roles. Note: "Tournament Organizer" is an exclusive role and cannot be combined with other roles. All other roles can be multi-selected together.'),
                style: theme.textTheme.bodyMedium,
              ),
              AppSpacing.gapLg,
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _selectableRoles.length,
                separatorBuilder: (_, __) => AppSpacing.gapSm,
                itemBuilder: (context, index) {
                  final role = _selectableRoles[index];
                  final isSelected = _selectedRoles.contains(role);

                  return RoleCardWidget(
                    role: role,
                    isSelected: isSelected,
                    onTap: () => _toggleRole(role),
                  );
                },
              ),
              AppSpacing.gapXl,
              AppButton(
                width: double.infinity,
                text: context.tr('Complete & Go to Dashboard'),
                isLoading: isLoading,
                onPressed: _handleComplete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

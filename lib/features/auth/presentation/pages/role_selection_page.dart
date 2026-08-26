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
    UserRole.coach,
    UserRole.academyOwner,
    UserRole.groundOwner,
    UserRole.organizer,
    UserRole.seller,
  ];

  void _toggleRole(UserRole role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        if (_selectedRoles.length > 1) {
          _selectedRoles.remove(role);
        }
      } else {
        _selectedRoles.add(role);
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
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is Authenticating;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Roles'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How will you use Sports Platform?',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.gapXs,
              Text(
                'Select all roles that apply. You can select multiple roles and switch contexts anytime.',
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
                text: 'Complete & Go to Dashboard',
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

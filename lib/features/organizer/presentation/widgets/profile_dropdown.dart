import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_profile.dart';

class ProfileDropdown extends StatelessWidget {
  final OrganizerProfile? organizer;
  final ValueChanged<String> onSelectOption;

  const ProfileDropdown({
    super.key,
    required this.organizer,
    required this.onSelectOption,
  });

  @override
  Widget build(BuildContext context) {
    final fullName = organizer?.fullName ?? 'Organizer User';
    final orgName = organizer?.organizationName ?? 'PlayXera Sports';

    return PopupMenuButton<String>(
      tooltip: 'Organizer Account',
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary,
            child: Text(
              fullName.isNotEmpty ? fullName[0].toUpperCase() : 'O',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
      onSelected: onSelectOption,
      itemBuilder: (ctx) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                orgName,
                style: const TextStyle(fontSize: 11, color: AppColors.primaryGreen),
              ),
              if (organizer?.email != null)
                Text(
                  organizer!.email,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              const Divider(height: 16),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 18),
              SizedBox(width: 10),
              Text('Organizer Profile'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 18),
              SizedBox(width: 10),
              Text('Organization Settings'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: Colors.red),
              SizedBox(width: 10),
              Text('Logout', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}

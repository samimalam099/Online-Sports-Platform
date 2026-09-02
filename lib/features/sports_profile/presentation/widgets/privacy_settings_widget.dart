import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/profile_visibility_settings.dart';
import '../providers/sports_profile_providers.dart';

class PrivacySettingsWidget extends ConsumerWidget {
  final String userId;
  final ProfileVisibilitySettings settings;

  const PrivacySettingsWidget({
    super.key,
    required this.userId,
    required this.settings,
  });

  void _update(WidgetRef ref, ProfileVisibilitySettings updated) {
    ref
        .read(sportsProfileRepositoryProvider)
        .updateVisibilitySettings(userId, updated);
    ref.invalidate(profileVisibilitySettingsProvider(userId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.privacy_tip_rounded, color: AppColors.secondary),
              AppSpacing.gapSm,
              Text(
                'Profile Privacy Settings',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          Text('Public Visibility Scope',
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          AppSpacing.gapXs,
          DropdownButton<VisibilityLevel>(
            value: settings.profileVisibility,
            isExpanded: true,
            items: VisibilityLevel.values.map((lvl) {
              return DropdownMenuItem(
                value: lvl,
                child: Text(lvl.displayName),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                _update(ref, settings.copyWith(profileVisibility: val));
              }
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Show Sports Interests'),
            subtitle: const Text('Allow others to view your sports & skills'),
            value: settings.sportsVisibility,
            onChanged: (val) =>
                _update(ref, settings.copyWith(sportsVisibility: val)),
          ),
          SwitchListTile(
            title: const Text('Show Achievements'),
            subtitle: const Text('Display earned tournament badges'),
            value: settings.achievementsVisibility,
            onChanged: (val) =>
                _update(ref, settings.copyWith(achievementsVisibility: val)),
          ),
          SwitchListTile(
            title: const Text('Hide Location Radius'),
            subtitle:
                const Text('Mask exact distance & city location publicly'),
            value: !settings.locationVisibility,
            onChanged: (val) =>
                _update(ref, settings.copyWith(locationVisibility: !val)),
          ),
        ],
      ),
    );
  }
}

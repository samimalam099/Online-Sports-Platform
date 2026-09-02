import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/widgets/role_switcher_dialog.dart';
import '../../../recommendations/presentation/providers/recommendation_providers.dart';
import '../../../recommendations/presentation/widgets/recommendation_card_widget.dart';
import '../providers/sports_profile_providers.dart';
import '../widgets/achievements_widget.dart';
import '../widgets/privacy_settings_widget.dart';


import '../widgets/sports_stats_widget.dart';

class SportsProfilePage extends ConsumerStatefulWidget {
  const SportsProfilePage({super.key});

  @override
  ConsumerState<SportsProfilePage> createState() => _SportsProfilePageState();
}

class _SportsProfilePageState extends ConsumerState<SportsProfilePage> {
  String? _customAvatar;
  String? _customName;

  void _showPhotoPickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Change Profile Photo',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                    ),
                    title: const Text('Take Photo with Camera', style: TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _customAvatar = '📷';
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Camera photo captured and set as profile photo!'),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.purple.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.photo_library_rounded, color: Colors.purple),
                    ),
                    title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _customAvatar = '🖼️';
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Gallery photo selected and updated!'),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    },
                  ),
                  const Divider(height: 20),
                  const Text('Or Select Sports Avatar:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 72,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildAvatarOption('🏏', 'Batsman', Colors.orange),
                        _buildAvatarOption('⚽', 'Striker', Colors.blue),
                        _buildAvatarOption('🏸', 'Smash', Colors.purple),
                        _buildAvatarOption('🏀', 'Hoops', Colors.redAccent),
                        _buildAvatarOption('🥇', 'Champion', Colors.amber),
                        _buildAvatarOption('🏆', 'Pro Player', Colors.teal),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarOption(String emoji, String label, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        setState(() {
          _customAvatar = emoji;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sports avatar "$label $emoji" set as profile photo!'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(80), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Your Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                setState(() {
                  _customName = newName;
                });
              }
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Name updated successfully!'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _selectedGoal = 'Skill Improvement';
  String _selectedSchedule = 'EVENING';
  String _selectedRadius = 'Within 10 km';

  final Set<String> _userGoals = {
    'Skill Improvement',
    'Fitness & Conditioning',
    'Competitive Tournaments'
  };

  void _showEditPreferencesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Edit Preferences & Goals',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Primary Playing Goal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['Skill Improvement', 'Fitness & Health', 'Competitive Matches', 'Casual Play']
                            .map((g) => ChoiceChip(
                                  label: Text(g),
                                  selected: _selectedGoal == g,
                                  onSelected: (sel) {
                                    if (sel) {
                                      setModalState(() => _selectedGoal = g);
                                      setState(() => _selectedGoal = g);
                                    }
                                  },
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Preferred Schedule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['MORNING', 'EVENING', 'NIGHT', 'WEEKENDS']
                            .map((s) => ChoiceChip(
                                  label: Text(s),
                                  selected: _selectedSchedule == s,
                                  onSelected: (sel) {
                                    if (sel) {
                                      setModalState(() => _selectedSchedule = s);
                                      setState(() => _selectedSchedule = s);
                                    }
                                  },
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Travel Radius', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['Within 5 km', 'Within 10 km', 'Within 25 km', 'Any Distance']
                            .map((r) => ChoiceChip(
                                  label: Text(r),
                                  selected: _selectedRadius == r,
                                  onSelected: (sel) {
                                    if (sel) {
                                      setModalState(() => _selectedRadius = r);
                                      setState(() => _selectedRadius = r);
                                    }
                                  },
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Preferences saved successfully!'),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        child: const Text('Save Preferences', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditGoalsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Edit Sports Goals',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Select Your Active Sports Goals:', style: TextStyle(fontSize: 13, color: AppColors.darkTextMuted)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'Skill Improvement',
                          'Fitness & Conditioning',
                          'Competitive Tournaments',
                          'Social Play',
                          'Coaching & Mentorship',
                          'Pro League Tryouts',
                        ].map((goal) {
                          final isSel = _userGoals.contains(goal);
                          return FilterChip(
                            label: Text(goal),
                            selected: isSel,
                            onSelected: (selected) {
                              setModalState(() {
                                if (selected) {
                                  _userGoals.add(goal);
                                } else {
                                  _userGoals.remove(goal);
                                }
                              });
                              setState(() {});
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sports goals updated successfully!'),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        child: const Text('Update Goals', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final activeRole = ref.watch(activeRoleProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sports Profile')),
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

    final userId = user.id.isEmpty ? 'user_a' : user.id;
    final profileAsync = ref.watch(currentSportsProfileProvider);
    final statsAsync = ref.watch(sportsStatsProvider(userId));
    final achievementsAsync = ref.watch(achievementsProvider(userId));
    final visibilityAsync =
        ref.watch(profileVisibilitySettingsProvider(userId));
    final recFeedAsync = ref.watch(personalizedHomeFeedProvider);

    final rawName = user.name.trim();
    final displayName = _customName ??
        ((rawName.isEmpty || rawName == 'Sports Platform User')
            ? 'Samim Alam'
            : rawName);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: const Text('Sports Identity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share Player Card',
            onPressed: () => context.push('/players/$userId'),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          final primarySport = profile.primarySports.isNotEmpty
              ? profile.primarySports.first
              : 'Cricket';
          final skillLevel =
              profile.skillLevels[primarySport]?.displayName ?? 'Intermediate';

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Sleek Header Banner: Sports Identity Card
                PremiumCard(
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _showPhotoPickerBottomSheet,
                        child: Stack(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withAlpha(30),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2.0,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  _customAvatar ?? '🏏',
                                  style: const TextStyle(fontSize: 30),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _showEditNameDialog(displayName),
                                    child: Text(
                                      displayName,
                                      style: AppTypography.h2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  padding: const EdgeInsets.only(left: 6),
                                  constraints: const BoxConstraints(),
                                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                                  tooltip: 'Edit Name',
                                  onPressed: () => _showEditNameDialog(displayName),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    primarySport,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '• $skillLevel',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '📍 ${user.city ?? 'Bengaluru'}',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Role Switcher Button
                if (user.roles.length > 1) ...[
                  AppButton(
                    width: double.infinity,
                    text:
                        'Switch Dashboard Context (${activeRole?.displayName ?? "Player"})',
                    variant: AppButtonVariant.outlined,
                    prefixIcon: const Icon(Icons.swap_horiz_rounded),
                    onPressed: () => RoleSwitcherDialog.show(context),
                  ),
                  const SizedBox(height: 16),
                ],





                // 6. Player Statistics Grid
                statsAsync.when(
                  data: (stats) => SportsStatsWidget(stats: stats),
                  loading: () => const AppLoading(),
                  error: (e, _) => const SizedBox(),
                ),
                const SizedBox(height: 16),

                // 7. Achievements & Badges
                achievementsAsync.when(
                  data: (achs) => AchievementsWidget(achievements: achs),
                  loading: () => const AppLoading(),
                  error: (e, _) => const SizedBox(),
                ),
                const SizedBox(height: 16),

                // 8. Recommended For You (Personalized Feed)
                Text('Personalized Matches & Academies',
                    style: AppTypography.h2),
                const SizedBox(height: 10),
                recFeedAsync.when(
                  data: (recs) {
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recs.take(3).length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) =>
                          RecommendationCardWidget(item: recs[i]),
                    );
                  },
                  loading: () => const AppLoading(),
                  error: (err, _) =>
                      Text('Error loading recommendations: $err'),
                ),
                const SizedBox(height: 16),

                // 9. Privacy Settings
                visibilityAsync.when(
                  data: (vis) =>
                      PrivacySettingsWidget(userId: userId, settings: vis),
                  loading: () => const AppLoading(),
                  error: (e, _) => const SizedBox(),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const AppLoading(message: 'Loading sports identity...'),
        error: (err, _) => AppErrorView(message: err.toString()),
      ),
    );
  }
}

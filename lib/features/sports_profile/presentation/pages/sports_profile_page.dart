import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/widgets/role_switcher_dialog.dart';
import '../providers/sports_profile_providers.dart';
import '../../../../core/localization/app_localizations.dart';

import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../grounds/domain/entities/ground_booking.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../policies/presentation/widgets/cancellation_quote_modal.dart';
import '../../../academies/presentation/providers/booking_providers.dart';
import '../../../academies/domain/entities/academy_booking.dart';
import '../../../academies/domain/entities/academy_membership.dart';
import '../../../academies/domain/entities/booking_enums.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../tournaments/domain/entities/tournament_registration.dart';
import '../../../coaches/presentation/providers/coach_providers.dart';
import '../../../coaches/domain/entities/coach_booking.dart';
import '../widgets/sport_performance_profile_section.dart';

class SportsProfilePage extends ConsumerStatefulWidget {
  const SportsProfilePage({super.key});

  @override
  ConsumerState<SportsProfilePage> createState() => _SportsProfilePageState();
}

class _SportsProfilePageState extends ConsumerState<SportsProfilePage> {
  String? _customAvatar;
  String? _customName;
  String? _customSport;
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final storage = ref.read(storageServiceProvider);
      final userId = ref.read(currentUserProvider)?.id ?? '';
      final savedPath = storage.getString('profile_image_path_$userId') ??
          storage.getString('profile_image_path');
      final savedEmoji = storage.getString('profile_avatar_emoji_$userId') ??
          storage.getString('profile_avatar_emoji');
      final savedSport = storage.getString('profile_custom_sport_$userId');
      final isValidPath = savedPath != null &&
          savedPath.isNotEmpty &&
          (savedPath.startsWith('data:') ||
              savedPath.startsWith('http') ||
              savedPath.startsWith('/uploads/') ||
              (!kIsWeb && File(savedPath).existsSync()));
      if (mounted) {
        setState(() {
          if (isValidPath) {
            _profileImagePath = savedPath;
          } else if (savedEmoji != null) {
            _customAvatar = savedEmoji;
          }
          if (savedSport != null && savedSport.trim().isNotEmpty) {
            _customSport = savedSport.trim();
          }
        });
      }
      // Auto-sync any previously local-only photo (base64 on Web OR device file path on Android/iOS) to MySQL
      if (userId.isNotEmpty &&
          savedPath != null &&
          savedPath.isNotEmpty &&
          !savedPath.startsWith('http') &&
          !savedPath.startsWith('/uploads/')) {
        try {
          String? dataUri;
          if (savedPath.startsWith('data:image')) {
            dataUri = savedPath;
          } else if (!kIsWeb) {
            final localFile = File(savedPath);
            if (localFile.existsSync()) {
              final bytes = await localFile.readAsBytes();
              final lower = savedPath.toLowerCase();
              final mime = lower.endsWith('.png')
                  ? 'image/png'
                  : (lower.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
              dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
            }
          }
          if (dataUri != null) {
            final api = ref.read(apiClientProvider);
            final res = await api
                .post('/players/me/avatar', data: {'imageBase64': dataUri});
            if (res is Map) {
              final d = res['data'] is Map ? res['data'] as Map : res;
              final url = (d['profileImage'] ?? '').toString().trim();
              if (url.isNotEmpty) {
                await storage.setString('profile_image_path_$userId', url);
                await storage.setString('profile_image_path', url);
                if (mounted) setState(() => _profileImagePath = url);
              }
            }
          }
        } catch (e) {
          debugPrint('[ProfileAvatarSync] Failed to sync avatar: $e');
        }
      }
    });
  }

  Future<String> _persistPickedImage(XFile file) async {
    final storage = ref.read(storageServiceProvider);
    final userId = ref.read(currentUserProvider)?.id ?? '';
    final bytes = await file.readAsBytes();
    final lower = file.path.toLowerCase();
    final mime = (file.mimeType != null && file.mimeType!.startsWith('image/'))
        ? file.mimeType!
        : (lower.endsWith('.png')
            ? 'image/png'
            : (lower.endsWith('.webp') ? 'image/webp' : 'image/jpeg'));
    final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
    String storedValue = kIsWeb ? dataUri : file.path;

    // Also sync to backend PlayerProfile.profileImage so organizer & scoring show this photo
    if (userId.isNotEmpty) {
      try {
        final api = ref.read(apiClientProvider);
        final res = await api.post('/players/me/avatar', data: {'imageBase64': dataUri});
        if (res is Map) {
          final data = res['data'] is Map ? res['data'] as Map : res;
          final uploadedUrl = (data['profileImage'] ?? '').toString().trim();
          if (uploadedUrl.isNotEmpty) {
            storedValue = uploadedUrl;
          }
        }
      } catch (e) {
        debugPrint('[ProfileAvatarUpload] Failed to upload avatar: $e');
      }
    }

    await storage.setString('profile_image_path_$userId', storedValue);
    await storage.setString('profile_image_path', storedValue);
    await storage.remove('profile_avatar_emoji_$userId');
    await storage.remove('profile_avatar_emoji');
    return storedValue;
  }

  ImageProvider? _resolveProfileImageProvider() {
    final p = _profileImagePath;
    if (p == null || p.isEmpty) return null;
    if (p.startsWith('data:')) {
      final commaIdx = p.indexOf(',');
      if (commaIdx != -1) {
        return MemoryImage(base64Decode(p.substring(commaIdx + 1)));
      }
      return null;
    }
    if (kIsWeb || p.startsWith('http') || p.startsWith('/uploads/')) {
      return NetworkImage(ImageUrlHelper.normalize(p));
    }
    final f = File(p);
    return f.existsSync() ? FileImage(f) : null;
  }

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
                      Text(
                        ctx.tr('Change Profile Photo'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                    title: Text(ctx.tr('Take Photo with Camera'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      try {
                        final picker = ImagePicker();
                        final XFile? photo = await picker.pickImage(
                          source: ImageSource.camera,
                          maxWidth: 1024,
                          maxHeight: 1024,
                          imageQuality: 85,
                        );
                        if (photo != null) {
                          final persisted = await _persistPickedImage(photo);
                          if (!mounted) return;
                          setState(() {
                            _profileImagePath = persisted;
                            _customAvatar = null;
                          });
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Camera photo captured and set as profile photo!')),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Failed to take photo: {error}', {'error': '$e'})),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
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
                    title: Text(ctx.tr('Choose from Gallery'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      try {
                        final picker = ImagePicker();
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1024,
                          maxHeight: 1024,
                          imageQuality: 85,
                        );
                        if (image != null) {
                          final persisted = await _persistPickedImage(image);
                          if (!mounted) return;
                          setState(() {
                            _profileImagePath = persisted;
                            _customAvatar = null;
                          });
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Gallery photo selected and updated!')),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Failed to pick image from gallery: {error}', {'error': '$e'})),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
                  ),
                  const Divider(height: 20),
                  Text(ctx.tr('Or Select Sports Avatar:'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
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
          _profileImagePath = null;
        });
        ref.read(storageServiceProvider).setString('profile_avatar_emoji', emoji);
        ref.read(storageServiceProvider).remove('profile_image_path');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Sports avatar "{label} {emoji}" set as profile photo!', {
              'label': context.tr(label),
              'emoji': emoji,
            })),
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
            Text(context.tr(label), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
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
        title: Text(ctx.tr('Edit Your Name')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: ctx.tr('Full Name'),
            hintText: ctx.tr('Enter your name'),
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                setState(() {
                  _customName = newName;
                });
                try {
                  await ref
                      .read(apiClientProvider)
                      .patch('/users/me', data: {'name': newName});
                  ref.invalidate(currentUserProvider);
                } catch (e) {
                  debugPrint('Failed to save name to backend: $e');
                }
              }
              if (!context.mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              final updatedMsg = context.tr('Name updated successfully!');
              if (ctx.mounted) Navigator.of(ctx).pop();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(updatedMsg),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            child: Text(ctx.tr('Save')),
          ),
        ],
      ),
    );
  }

  void _showEditSportDialog(String currentSport) {
    final controller = TextEditingController(text: currentSport);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(ctx.tr('Edit Your Sport')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: ctx.tr('Your Sport'),
                hintText: ctx.tr('e.g. Volleyball, Football, Cricket'),
                prefixIcon: const Icon(Icons.sports_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ['Volleyball', 'Cricket', 'Football', 'Badminton', 'Kabaddi', 'Basketball']
                  .map(
                    (s) => ActionChip(
                      label: Text(ctx.tr(s), style: const TextStyle(fontSize: 11)),
                      onPressed: () => controller.text = s,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final newSport = controller.text.trim();
              final userId = ref.read(currentUserProvider)?.id ?? '';
              setState(() => _customSport = newSport);
              final storage = ref.read(storageServiceProvider);
              if (newSport.isNotEmpty) {
                await storage.setString('profile_custom_sport_$userId', newSport);
              } else {
                await storage.remove('profile_custom_sport_$userId');
              }
              try {
                await ref
                    .read(apiClientProvider)
                    .patch('/players/me', data: {'preferredSport': newSport});
                ref.invalidate(currentSportsProfileProvider);
              } catch (e) {
                debugPrint('Failed to save sport to backend: $e');
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(ctx.tr('Save')),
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
                          Text(
                            ctx.tr('Edit Preferences & Goals'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(ctx.tr('Primary Playing Goal'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['Skill Improvement', 'Fitness & Health', 'Competitive Matches', 'Casual Play']
                            .map((g) => ChoiceChip(
                                  label: Text(ctx.tr(g)),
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
                      Text(ctx.tr('Preferred Schedule'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['MORNING', 'EVENING', 'NIGHT', 'WEEKENDS']
                            .map((s) => ChoiceChip(
                                  label: Text(ctx.tr(s)),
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
                      Text(ctx.tr('Travel Radius'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['Within 5 km', 'Within 10 km', 'Within 25 km', 'Any Distance']
                            .map((r) => ChoiceChip(
                                  label: Text(ctx.tr(r)),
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
                            SnackBar(
                              content: Text(context.tr('Preferences saved successfully!')),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        child: Text(ctx.tr('Save Preferences'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                          Text(
                            ctx.tr('Edit Sports Goals'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(ctx.tr('Select Your Active Sports Goals:'), style: const TextStyle(fontSize: 13, color: AppColors.darkTextMuted)),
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
                            label: Text(ctx.tr(goal)),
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
                            SnackBar(
                              content: Text(context.tr('Sports goals updated successfully!')),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        child: Text(ctx.tr('Update Goals'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        appBar: AppBar(title: Text(context.tr('my_profile'))),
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

    final userId = user.id;
    final profileAsync = ref.watch(currentSportsProfileProvider);

    final rawName = user.name.trim();
    final displayName = _customName ??
        ((rawName.isEmpty || rawName == 'Sports Platform User')
            ? context.tr('Player')
            : rawName);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: context.tr('Back'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(context.tr('my_profile')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.tr('Settings & Legal'),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: context.tr('Share Player Card'),
            onPressed: () => context.push('/players/$userId'),
          ),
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
      body: profileAsync.when(
        data: (profile) {
          final primarySport = (_customSport != null
                  ? _customSport!
                  : (profile.primarySports.isNotEmpty
                      ? profile.primarySports.first
                      : ''))
              .trim();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(playerPerformanceOverviewProvider(null));
              ref.invalidate(playerGoalsRemoteProvider);
              ref.invalidate(currentSportsProfileProvider);
            },
            child: SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Pro Athlete Identity Card (Sports Passport)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(40),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(color: AppColors.primary.withAlpha(80), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: _showPhotoPickerBottomSheet,
                              child: Stack(
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary.withAlpha(40),
                                      border: Border.all(
                                        color: AppColors.primary,
                                        width: 2.5,
                                      ),
                                      image: _resolveProfileImageProvider() != null
                                          ? DecorationImage(
                                              image: _resolveProfileImageProvider()!,
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: _resolveProfileImageProvider() == null
                                        ? Center(
                                            child: Text(
                                              _customAvatar ?? '🏅',
                                              style: const TextStyle(fontSize: 34),
                                            ),
                                          )
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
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
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 18,
                                        color: Colors.amber,
                                      ),
                                      IconButton(
                                        padding: const EdgeInsets.only(left: 6),
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(Icons.edit_outlined, size: 16, color: Colors.white70),
                                        tooltip: context.tr('Edit Name'),
                                        onPressed: () => _showEditNameDialog(displayName),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () => _showEditSportDialog(primarySport),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white12,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.white24),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            primarySport.isNotEmpty
                                                ? context.tr(primarySport)
                                                : context.tr('Add Sport'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.edit_outlined,
                                            size: 12,
                                            color: Colors.white70,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_rounded, size: 13, color: Colors.white70),
                                      const SizedBox(width: 3),
                                      Text(
                                        user.city ?? 'Bengaluru, KA',
                                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'ID: PX-${userId.length >= 5 ? userId.substring(0, 5).toUpperCase() : "10099"}',
                                        style: const TextStyle(fontSize: 11, color: Colors.white38, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
                    text: context.tr('Switch Dashboard Context ({role})', {
                      'role': context.tr(activeRole?.displayName ?? 'Player'),
                    }),
                    variant: AppButtonVariant.outlined,
                    prefixIcon: const Icon(Icons.swap_horiz_rounded),
                    onPressed: () => RoleSwitcherDialog.show(context),
                  ),
                  const SizedBox(height: 16),
                ],





                // Temporarily disabled sections per user request:
                // Sports Statistics, My Achievements, Personalized Matches & Academies, Profile Privacy Settings
                /*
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
                */

                // Official Sport-Wise Performance Profile
                const SportPerformanceProfileSection(),
                const SizedBox(height: 16),

                // Live User Activity, Bookings & Tournament Registrations Section
                const _MyActivityBookingsSection(),
                const SizedBox(height: 32),
              ],
            ),
          ));
        },
        loading: () => AppLoading(message: context.tr('Loading sports identity...')),
        error: (err, _) => AppErrorView(message: err.toString()),
      ),
    );
  }

  Widget _buildCardActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white70),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyActivityBookingsSection extends ConsumerStatefulWidget {
  const _MyActivityBookingsSection();

  @override
  ConsumerState<_MyActivityBookingsSection> createState() =>
      __MyActivityBookingsSectionState();
}

class __MyActivityBookingsSectionState
    extends ConsumerState<_MyActivityBookingsSection> {
  int _selectedCategory = 0; // 0: All, 1: Grounds, 2: Academies, 3: Tournaments, 4: Coaches
  final Map<String, String> _customNames = {};

  void _showAddNewBookingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(ctx.tr('Add New Booking or Registration'),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Colors.greenAccent, child: Icon(Icons.stadium_rounded, color: Colors.green)),
                      title: Text(ctx.tr('Book a Sports Ground / Turf'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ctx.tr('Find nearby grounds & reserve slot')),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.push(AppRoutes.grounds);
                      },
                    ),
                    ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Color(0xFF10B981), child: Icon(Icons.add_location_alt_rounded, color: Colors.white)),
                      title: Text(ctx.tr('Register / Add New Ground or Turf'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ctx.tr('List your venue, get Admin verified & take bookings')),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.push(AppRoutes.groundAdd);
                      },
                    ),
                    ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Colors.amberAccent, child: Icon(Icons.emoji_events_rounded, color: Colors.amber)),
                      title: Text(ctx.tr('Register for a Tournament'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ctx.tr('Join upcoming leagues & competitions')),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.push(AppRoutes.tournaments);
                      },
                    ),
                    ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Colors.blueAccent, child: Icon(Icons.school_rounded, color: Colors.blue)),
                      title: Text(ctx.tr('Enroll in an Academy'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ctx.tr('Explore sports academies & coaching batches')),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.push(AppRoutes.academies);
                      },
                    ),
                    ListTile(
                      leading: const CircleAvatar(
                          backgroundColor: Colors.purpleAccent, child: Icon(Icons.sports_rounded, color: Colors.purple)),
                      title: Text(ctx.tr('Book a Personal Coach'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ctx.tr('Get 1-on-1 expert sports coaching')),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.push(AppRoutes.coaches);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showBookingDetailAndEditModal({
    required String id,
    required String title,
    required String subtitle,
    required String currentName,
    required String status,
    required IconData icon,
    required Color color,
    VoidCallback? onOpenPage,
    VoidCallback? onCancel,
  }) {
    final controller = TextEditingController(text: _customNames[id] ?? currentName);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis),
                          Text('${ctx.tr('Ref ID')}: $id • ${ctx.tr('Status')}: ${ctx.tr(status)}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text('${ctx.tr('Details')}: $subtitle',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 16),
                Text(ctx.tr('Edit Team / Booking Name or Notes:'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: ctx.tr('Team / Display Name'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (onOpenPage != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            onOpenPage();
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(ctx.tr('Open Page')),
                        ),
                      ),
                    if (onOpenPage != null) const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final newName = controller.text.trim();
                          if (newName.isNotEmpty) {
                            setState(() {
                              _customNames[id] = newName;
                            });
                          }
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Details saved successfully!')),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        },
                        icon: const Icon(Icons.save_rounded, size: 16),
                        label: Text(ctx.tr('Save Changes')),
                      ),
                    ),
                  ],
                ),
                if (onCancel != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onCancel();
                      },
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: Text(ctx.tr('Cancel Booking (View Policy & Refund)')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleCancelGroundBooking(GroundBooking gb) {
    CancellationQuoteModal.show(
      context,
      bookingId: gb.id,
      onCancelledSuccess: () {
        ref.read(myGroundBookingsProvider.notifier).fetchBookings();
        ref.invalidate(multiDateResourceAvailabilityProvider);
        ref.invalidate(resourceAvailabilityProvider);
        ref.invalidate(selectedDateSlotsMapProvider);
      },
    );
  }

  void _handleCancelAcademyMembership(AcademyMembership m) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Cancel Academy Membership')),
        content: Text(ctx.tr('Are you sure you want to cancel your enrollment in {academy}?', {'academy': m.academyName})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('No, Keep')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('Yes, Cancel')),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final repo = ref.read(academyMembershipRepositoryProvider);
      final result = await repo.leaveAcademy(membershipId: m.id);
      if (mounted) {
        result.fold(
          onSuccess: (_) {
            ref.invalidate(myMembershipsProvider);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('Academy enrollment cancelled successfully'))),
            );
          },
          onFailure: (f) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('Failed to cancel enrollment: {error}', {'error': f.message}))),
            );
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groundBookingsAsync = ref.watch(myGroundBookingsProvider);
    final academyMembershipsAsync = ref.watch(myMembershipsProvider);
    final academyBookingsAsync = ref.watch(myBookingsProvider);
    final tournamentRegsAsync = ref.watch(myRegistrationsProvider);
    final coachBookingsAsync = ref.watch(myCoachBookingsProvider);

    final groundBookings = groundBookingsAsync.valueOrNull ?? [];
    final academyMemberships = academyMembershipsAsync.valueOrNull ?? [];
    final academyBookings = academyBookingsAsync.valueOrNull ?? [];
    final tournamentRegs = tournamentRegsAsync.valueOrNull ?? [];
    final coachBookings = coachBookingsAsync.valueOrNull ?? [];

    final totalCount = groundBookings.length +
        academyMemberships.length +
        academyBookings.length +
        tournamentRegs.length +
        coachBookings.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bookmark_added_rounded,
                color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr('My Bookings & Registrations'),
                style: AppTypography.h2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                context.tr('{count} Items', {'count': '$totalCount'}),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter chips bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(0, '${context.tr('All')} ($totalCount)'),
              const SizedBox(width: 6),
              _buildFilterChip(1, '${context.tr('grounds')} (${groundBookings.length})'),
              const SizedBox(width: 6),
              _buildFilterChip(
                  2, '${context.tr('academies')} (${academyMemberships.length + academyBookings.length})'),
              const SizedBox(width: 6),
              _buildFilterChip(3, '${context.tr('tournaments')} (${tournamentRegs.length})'),
              const SizedBox(width: 6),
              _buildFilterChip(4, '${context.tr('coaches')} (${coachBookings.length})'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (totalCount == 0)
          Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 36, color: Colors.grey),
                const SizedBox(height: 8),
                Text(
                  context.tr('No Bookings or Registrations Yet'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Your booked ground slots, academy memberships, and tournament registrations will automatically appear here.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              // 1. Ground Bookings
              if (_selectedCategory == 0 || _selectedCategory == 1)
                ...groundBookings.map((gb) => _buildGroundCard(gb)),

              // 2. Academy Memberships & Bookings
              if (_selectedCategory == 0 || _selectedCategory == 2) ...[
                ...academyMemberships.map((m) => _buildMembershipCard(m)),
                ...academyBookings.map((b) => _buildAcademyBookingCard(b)),
              ],

              // 3. Tournament Registrations
              if (_selectedCategory == 0 || _selectedCategory == 3)
                ...tournamentRegs.map((tr) => _buildTournamentRegCard(tr)),

              // 4. Coach Bookings
              if (_selectedCategory == 0 || _selectedCategory == 4)
                ...coachBookings.map((cb) => _buildCoachBookingCard(cb)),
            ],
          ),
      ],
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSel = _selectedCategory == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSel,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.grey.shade100,
      labelStyle: TextStyle(
        color: isSel ? Colors.white : AppColors.darkText,
        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (sel) {
        if (sel) setState(() => _selectedCategory = index);
      },
    );
  }

  Widget _buildGroundCard(GroundBooking gb) {
    final amount = (gb.totalAmountInPaise / 100).toStringAsFixed(0);
    final displayName = _customNames[gb.id] ?? gb.venueName;
    final isCancelled = gb.status == GroundBookingStatus.cancelled;
    final isConfirmed = gb.status == GroundBookingStatus.confirmed;

    final statusBgColor = isCancelled
        ? Colors.red.shade100
        : (isConfirmed ? Colors.green.shade100 : Colors.amber.shade100);
    final statusTextColor = isCancelled
        ? Colors.red.shade800
        : (isConfirmed ? Colors.green.shade800 : Colors.amber.shade900);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        onTap: () => _showBookingDetailAndEditModal(
          id: gb.id,
          title: displayName,
          subtitle: '${gb.resourceName} • ${gb.sportName}\n📅 ${gb.date} (${gb.startTime} - ${gb.endTime})',
          currentName: displayName,
          status: gb.status.name.toUpperCase(),
          icon: isCancelled ? Icons.event_busy_rounded : Icons.stadium_rounded,
          color: isCancelled ? Colors.red : Colors.green,
          onOpenPage: () => context.push('/ground/${gb.venueId}'),
          onCancel: isConfirmed ? () => _handleCancelGroundBooking(gb) : null,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isCancelled ? Colors.red : Colors.green).withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isCancelled ? Icons.event_busy_rounded : Icons.stadium_rounded,
            color: isCancelled ? Colors.red : Colors.green,
          ),
        ),
        title: Text(
          displayName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            decoration: isCancelled ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${gb.resourceName} • ${gb.sportName}\n📅 ${gb.date} (${gb.startTime} - ${gb.endTime})',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹$amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCancelled ? Colors.grey : AppColors.primary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    context.tr(gb.status.name.toUpperCase()),
                    style: TextStyle(
                      color: statusTextColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            if (isConfirmed)
              IconButton(
                icon: const Icon(Icons.cancel_outlined, size: 20, color: Colors.red),
                tooltip: context.tr('Cancel Booking'),
                onPressed: () => _handleCancelGroundBooking(gb),
              ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
              tooltip: context.tr('Edit / Details'),
              onPressed: () => _showBookingDetailAndEditModal(
                id: gb.id,
                title: displayName,
                subtitle: '${gb.resourceName} • ${gb.sportName}\n📅 ${gb.date} (${gb.startTime} - ${gb.endTime})',
                currentName: displayName,
                status: gb.status.name.toUpperCase(),
                icon: isCancelled ? Icons.event_busy_rounded : Icons.stadium_rounded,
                color: isCancelled ? Colors.red : Colors.green,
                onOpenPage: () => context.push('/ground/${gb.venueId}'),
                onCancel: isConfirmed ? () => _handleCancelGroundBooking(gb) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard(AcademyMembership m) {
    final displayName = _customNames[m.id] ?? m.academyName;
    final isActive = m.status == MembershipStatus.active;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        onTap: () => _showBookingDetailAndEditModal(
          id: m.id,
          title: displayName,
          subtitle: context.tr('{sportName} • {planName} ({batchName})\nRef: {membershipNumber}', {'sportName': '${m.sportName}', 'planName': '${m.planName}', 'batchName': '${m.batchName}', 'membershipNumber': '${m.membershipNumber}'}),
          currentName: displayName,
          status: m.status.name.toUpperCase(),
          icon: Icons.school_rounded,
          color: Colors.blue,
          onOpenPage: () => context.push('/academy/${m.academyId}'),
          onCancel: isActive ? () => _handleCancelAcademyMembership(m) : null,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.school_rounded, color: Colors.blue),
        ),
        title: Text(displayName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(
          context.tr('{sportName} • {planName} ({batchName})\nRef: {membershipNumber}', {'sportName': '${m.sportName}', 'planName': '${m.planName}', 'batchName': '${m.batchName}', 'membershipNumber': '${m.membershipNumber}'}),
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                context.tr(m.status.name.toUpperCase()),
                style: TextStyle(
                    color: Colors.blue.shade800,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
            if (isActive)
              IconButton(
                icon: const Icon(Icons.cancel_outlined, size: 20, color: Colors.red),
                tooltip: context.tr('Cancel Enrollment'),
                onPressed: () => _handleCancelAcademyMembership(m),
              ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
              onPressed: () => _showBookingDetailAndEditModal(
                id: m.id,
                title: displayName,
                subtitle: context.tr('{sportName} • {planName} ({batchName})\nRef: {membershipNumber}', {'sportName': '${m.sportName}', 'planName': '${m.planName}', 'batchName': '${m.batchName}', 'membershipNumber': '${m.membershipNumber}'}),
                currentName: displayName,
                status: m.status.name.toUpperCase(),
                icon: Icons.school_rounded,
                color: Colors.blue,
                onOpenPage: () => context.push('/academy/${m.academyId}'),
                onCancel: isActive ? () => _handleCancelAcademyMembership(m) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademyBookingCard(AcademyBooking b) {
    final amount = (b.totalAmountInPaise / 100).toStringAsFixed(0);
    final displayName = _customNames[b.id] ?? b.academyName;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        onTap: () => _showBookingDetailAndEditModal(
          id: b.id,
          title: displayName,
          subtitle: context.tr('{sportName} • {batchName}\nBooking #: {id}', {'sportName': '${b.sportName}', 'batchName': '${b.batchName}', 'id': '${b.id}'}),
          currentName: displayName,
          status: b.status.name.toUpperCase(),
          icon: Icons.fitness_center_rounded,
          color: Colors.teal,
          onOpenPage: () => context.push('/academy/${b.academyId}'),
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.teal.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.fitness_center_rounded, color: Colors.teal),
        ),
        title: Text(displayName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(
          context.tr('{sportName} • {batchName}\nBooking #: {id}', {'sportName': '${b.sportName}', 'batchName': '${b.batchName}', 'id': '${b.id}'}),
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹$amount',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    context.tr(b.status.name.toUpperCase()),
                    style: TextStyle(
                        color: Colors.teal.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
              onPressed: () => _showBookingDetailAndEditModal(
                id: b.id,
                title: displayName,
                subtitle: context.tr('{sportName} • {batchName}\nBooking #: {id}', {'sportName': '${b.sportName}', 'batchName': '${b.batchName}', 'id': '${b.id}'}),
                currentName: displayName,
                status: b.status.name.toUpperCase(),
                icon: Icons.fitness_center_rounded,
                color: Colors.teal,
                onOpenPage: () => context.push('/academy/${b.academyId}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTournamentRegCard(TournamentRegistration tr) {
    final amount = (tr.totalAmountInPaise / 100).toStringAsFixed(0);
    final displayName = _customNames[tr.id] ?? tr.teamName ?? "Individual";
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        onTap: () => _showBookingDetailAndEditModal(
          id: tr.id,
          title: tr.tournamentName,
          subtitle: 'Team: $displayName • Reg Date: ${tr.createdAt.toString().split(" ")[0]}',
          currentName: displayName,
          status: tr.status.name.toUpperCase(),
          icon: Icons.emoji_events_rounded,
          color: Colors.amber,
          onOpenPage: () => context.push('/tournament/${tr.tournamentId}'),
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.amber.withAlpha(35),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.emoji_events_rounded, color: Colors.amber),
        ),
        title: Text(tr.tournamentName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(
          'Team: $displayName • Reg ID: ${tr.id}\nRegistered: ${tr.createdAt.toString().split(" ")[0]}',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹$amount',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    context.tr(tr.status.name.toUpperCase()),
                    style: TextStyle(
                        color: Colors.amber.shade900,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
              onPressed: () => _showBookingDetailAndEditModal(
                id: tr.id,
                title: tr.tournamentName,
                subtitle: 'Team: $displayName • Reg Date: ${tr.createdAt.toString().split(" ")[0]}',
                currentName: displayName,
                status: tr.status.name.toUpperCase(),
                icon: Icons.emoji_events_rounded,
                color: Colors.amber,
                onOpenPage: () => context.push('/tournament/${tr.tournamentId}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoachBookingCard(CoachBooking cb) {
    final amount = (cb.totalAmountInPaise / 100).toStringAsFixed(0);
    final displayName = _customNames[cb.id] ?? cb.coachName;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        onTap: () => _showBookingDetailAndEditModal(
          id: cb.id,
          title: displayName,
          subtitle: '${cb.sportName} • ${cb.coachingType.name}\n📅 ${cb.date} (${cb.startTime} - ${cb.endTime})',
          currentName: displayName,
          status: cb.status.name.toUpperCase(),
          icon: Icons.sports_rounded,
          color: Colors.purple,
          onOpenPage: () => context.push('/coach/${cb.coachId}'),
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.purple.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.sports_rounded, color: Colors.purple),
        ),
        title: Text(displayName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(
          '${cb.sportName} • ${cb.coachingType.name}\n📅 ${cb.date} (${cb.startTime} - ${cb.endTime})',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹$amount',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    context.tr(cb.status.name.toUpperCase()),
                    style: TextStyle(
                        color: Colors.purple.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
              onPressed: () => _showBookingDetailAndEditModal(
                id: cb.id,
                title: displayName,
                subtitle: '${cb.sportName} • ${cb.coachingType.name}\n📅 ${cb.date} (${cb.startTime} - ${cb.endTime})',
                currentName: displayName,
                status: cb.status.name.toUpperCase(),
                icon: Icons.sports_rounded,
                color: Colors.purple,
                onOpenPage: () => context.push('/coach/${cb.coachId}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

import '../../../../core/localization/app_localizations.dart';
class CreateProfilePage extends StatefulWidget {
  const CreateProfilePage({super.key});

  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController =
      TextEditingController(text: 'Bengaluru');
  final TextEditingController _stateController =
      TextEditingController(text: 'Karnataka');

  final List<String> _availableSports = [
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Swimming',
    'Table Tennis',
    'Pickleball',
    'Athletics',
  ];

  final Set<String> _selectedSports = {'Cricket', 'Football'};

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _handleContinue() {
    if (!_formKey.currentState!.validate()) return;

    context.push(
      AppRoutes.roleSelection,
      extra: {
        'name': _nameController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'sports': _selectedSports.toList(),
      },
    );
  }

  String? _selectedAvatarAsset;
  String? _pickedImagePath;

  void _showPhotoPickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ctx.tr('Add Profile Photo'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                ),
                title: Text(ctx.tr('Take Photo with Camera'), style: TextStyle(fontWeight: FontWeight.bold)),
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
                      setState(() {
                        _pickedImagePath = photo.path;
                        _selectedAvatarAsset = null;
                      });
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Camera photo captured and set as profile picture!')),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Failed to take photo: {e}', {'e': '$e'})),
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
                title: Text(ctx.tr('Choose from Gallery'), style: TextStyle(fontWeight: FontWeight.bold)),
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
                      setState(() {
                        _pickedImagePath = image.path;
                        _selectedAvatarAsset = null;
                      });
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Gallery photo selected and updated!')),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Failed to pick photo from gallery: {e}', {'e': '$e'})),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
              ),
              const Divider(height: 24),
              Text(ctx.tr('Or Pick a Sports Avatar:'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildAvatarPresetOption('⚽', 'Striker', Colors.blue),
                    _buildAvatarPresetOption('🏏', 'Batsman', Colors.orange),
                    _buildAvatarPresetOption('🏸', 'Smash', Colors.purple),
                    _buildAvatarPresetOption('🏀', 'Hoops', Colors.redAccent),
                    _buildAvatarPresetOption('🥇', 'Champion', Colors.amber),
                    _buildAvatarPresetOption('🏆', 'Pro Player', Colors.teal),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarPresetOption(String emoji, String label, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        setState(() {
          _selectedAvatarAsset = emoji;
          _pickedImagePath = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Sports avatar "{label} {emoji}" set as your profile photo!', {'label': '$label', 'emoji': '$emoji'})),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Create Profile')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Set Up Your Sports Profile'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  context.tr('Tell us about yourself to personalize your sports platform experience.'),
                  style: theme.textTheme.bodyMedium,
                ),
                AppSpacing.gapLg,

                // Avatar Photo Picker Component
                Center(
                  child: GestureDetector(
                    onTap: _showPhotoPickerBottomSheet,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundColor: AppColors.primary.withAlpha(30),
                          backgroundImage: _pickedImagePath == null
                              ? null
                              : (kIsWeb
                                  ? NetworkImage(_pickedImagePath!) as ImageProvider
                                  : (File(_pickedImagePath!).existsSync()
                                      ? FileImage(File(_pickedImagePath!))
                                      : null)),
                          child: (_pickedImagePath == null || (!kIsWeb && !File(_pickedImagePath!).existsSync()))
                              ? (_selectedAvatarAsset != null
                                  ? Text(
                                      _selectedAvatarAsset!,
                                      style: const TextStyle(fontSize: 48),
                                    )
                                  : const Icon(
                                      Icons.person_rounded,
                                      size: 60,
                                      color: AppColors.primary,
                                    ))
                              : null,
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(50),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                AppTextField(
                  label: context.tr('Full Name'),
                  hint: context.tr('e.g. Rahul Sharma'),
                  controller: _nameController,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                AppSpacing.gapMd,

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: context.tr('City'),
                        controller: _cityController,
                        prefixIcon: const Icon(Icons.location_city_outlined),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: AppTextField(
                        label: context.tr('State'),
                        controller: _stateController,
                        prefixIcon: const Icon(Icons.map_outlined),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,

                Text(
                  context.tr('Preferred Sports'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.gapSm,

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableSports.map((sport) {
                    final isSelected = _selectedSports.contains(sport);
                    return FilterChip(
                      label: Text(context.tr(sport)),
                      selected: isSelected,
                      selectedColor: AppColors.primary.withAlpha(40),
                      checkmarkColor: AppColors.primary,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedSports.add(sport);
                          } else {
                            if (_selectedSports.length > 1) {
                              _selectedSports.remove(sport);
                            }
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                AppSpacing.gapXl,

                AppButton(
                  width: double.infinity,
                  text: context.tr('Continue to Role Selection'),
                  onPressed: _handleContinue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

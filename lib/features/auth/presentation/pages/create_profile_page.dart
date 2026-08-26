import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Profile'),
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
                  'Set Up Your Sports Profile',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  'Tell us about yourself to personalize your sports platform experience.',
                  style: theme.textTheme.bodyMedium,
                ),
                AppSpacing.gapLg,

                // Avatar Placeholder
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppColors.primary.withAlpha(30),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 56,
                          color: AppColors.primary,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: AppColors.darkBackground,
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Profile photo upload ready for cloud storage phase.'),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                AppTextField(
                  label: 'Full Name',
                  hint: 'e.g. Rahul Sharma',
                  controller: _nameController,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                AppSpacing.gapMd,

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'City',
                        controller: _cityController,
                        prefixIcon: const Icon(Icons.location_city_outlined),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: AppTextField(
                        label: 'State',
                        controller: _stateController,
                        prefixIcon: const Icon(Icons.map_outlined),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,

                Text(
                  'Preferred Sports',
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
                      label: Text(sport),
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
                  text: 'Continue to Role Selection',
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

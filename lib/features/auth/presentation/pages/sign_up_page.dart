import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/services/location_service.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/location_selector_bottom_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'PLAYER';
  bool _isLoadingLocations = false;
  String? _locationError;

  final RegExp _emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
  final RegExp _phoneRegex = RegExp(r'^[0-9]{10}$');

  @override
  void initState() {
    super.initState() ;
    _initLocations();
  }

  Future<void> _initLocations() async {
    final locationService = ref.read(locationServiceProvider);
    if (!locationService.isLoaded) {
      setState(() {
        _isLoadingLocations = true;
        _locationError = null;
      });
      try {
        await locationService.loadLocations();
        if (mounted) {
          setState(() {
            _locationError = null;
          });
        }
      } catch (e, stack) {
        debugPrint('Location load error: $e\n$stack');
        if (mounted) {
          setState(() {
            _locationError = 'Failed to load location data. Tap here or restart app to retry.';
          });
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoadingLocations = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _organizationController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _selectState() async {
    final locationService = ref.read(locationServiceProvider);
    if (!locationService.isLoaded) {
      await _initLocations();
    }

    if (!mounted) return;
    final states = locationService.getStateNames();
    if (states.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Location data not loaded yet. Please wait.')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;
    final selected = await LocationSelectorBottomSheet.show(
      context: context,
      title: 'Select State',
      searchHint: 'Search state or union territory...',
      items: states,
      selectedItem: _stateController.text,
    );

    if (selected != null && selected != _stateController.text) {
      setState(() {
        _stateController.text = selected;
        _districtController.clear(); // Clear previous district on state change
      });

      // Automatically open District selector for the newly selected state
      _selectDistrict();
    }
  }

  Future<void> _selectDistrict() async {
    final stateName = _stateController.text.trim();
    if (stateName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please select a state first.')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final locationService = ref.read(locationServiceProvider);
    final districts = locationService.getDistrictsForState(stateName);

    if (districts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('No districts found for {stateName}.', {'stateName': '$stateName'})),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final selected = await LocationSelectorBottomSheet.show(
      context: context,
      title: 'Select City / District',
      searchHint: 'Search district in $stateName...',
      items: districts,
      selectedItem: _districtController.text,
    );

    if (selected != null) {
      setState(() {
        _districtController.text = selected;
      });
    }
  }

  void _navigateToUserDashboard() {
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

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final stateName = _stateController.text.trim();
    final districtName = _districtController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty || email.isEmpty || phone.isEmpty || stateName.isEmpty || districtName.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('All fields are mandatory. Please complete all required information.')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Name must be at least 2 characters long.')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final locationService = ref.read(locationServiceProvider);
    if (!locationService.isValidDistrict(stateName, districtName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please select a valid district for {stateName}.', {'stateName': '$stateName'})),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'ORGANIZER' && _organizationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Organization Name is required for Organizers')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'COACH' && _specializationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Specialization is required for Coaches')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please enter a valid Gmail / Email address (e.g. user@gmail.com)')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_phoneRegex.hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please enter a valid 10-digit mobile number')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Passwords do not match')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).register(
          name: name,
          email: email,
          phone: phone,
          password: password,
          role: _selectedRole,
          city: districtName,
          stateName: stateName,
          organizationName: _organizationController.text.trim(),
          specialization: _specializationController.text.trim(),
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Account created successfully! Welcome to Playxera.')),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      _navigateToUserDashboard();
    } else if (mounted) {
      final authState = ref.read(authNotifierProvider);
      final errorMsg = authState is AuthError ? authState.message : 'Registration failed. Please check inputs or connectivity.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is Authenticating;

    const brandNavy = Color(0xFF003D68);
    const bgCream = Color(0xFFFAF7F0);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121820) : bgCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : brandNavy),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.login);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/app_icon.png',
                          height: 50,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        Transform.translate(
                          offset: const Offset(-2, 0),
                          child: Text(
                            'PLAYXERA',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: isDark ? Colors.white : brandNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    context.tr('Create Account'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr('Join the ultimate sports platform'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    context.tr('Select Role *'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white70 : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildRoleChip('PLAYER', 'Player', Icons.sports_score_rounded, brandNavy, isDark),
                      const SizedBox(width: 6),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 6),
                      _buildRoleChip('GROUND_OWNER', 'Ground & Academy', Icons.business_center_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Full Name is required *';
                      if (val.trim().length < 2) return 'Name must be at least 2 characters long *';
                      return null;
                    },
                    decoration: _inputDecoration('Full Name *', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Email address is required *';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com) *', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Mobile number is required *';
                      if (!_phoneRegex.hasMatch(val.trim())) return 'Enter a valid 10-digit mobile number';
                      return null;
                    },
                    decoration: _inputDecoration('Mobile Number (10 digits) *', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Organization Name is required *' : null,
                      decoration: _inputDecoration('Organization Name *', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Specialization is required *' : null,
                      decoration: _inputDecoration('Specialization *', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Side-by-side State and City / District Dropdowns
                  Row(
                    children: [
                      // State Field
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectState,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'Please select a state.' : null,
                              decoration: _inputDecoration(
                                'Select State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: _isLoadingLocations
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: Padding(
                                          padding: EdgeInsets.all(12.0),
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                      )
                                    : const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // City / District Field
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectDistrict,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _districtController,
                              readOnly: true,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please select a city or district.';
                                }
                                return null;
                              },
                              decoration: _inputDecoration(
                                'Select City / District',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: _stateController.text.isEmpty
                                      ? Colors.grey
                                      : brandNavy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_locationError != null) ...[
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _initLocations,
                      child: Text(
                        _locationError!,
                        style: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    onChanged: (_) => setState(() {}),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Password is required *';
                      return null;
                    },
                    decoration: _inputDecoration(
                      'Password *',
                      Icons.lock_outlined,
                      brandNavy,
                      isDark,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: brandNavy,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Please confirm password *';
                      if (val != _passwordController.text) return 'Passwords do not match';
                      return null;
                    },
                    decoration: _inputDecoration(
                      'Confirm Password *',
                      Icons.lock_outlined,
                      brandNavy,
                      isDark,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: brandNavy,
                        ),
                        onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandNavy,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: isLoading ? null : _handleSignUp,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  context.tr('CREATE ACCOUNT'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.tr('Already have an account? '),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white70 : Colors.grey.shade700,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.login);
                          }
                        },
                        child: Text(
                          context.tr('LOG IN'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: brandNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip(String value, String label, IconData icon, Color brandNavy, bool isDark) {
    final selected = _selectedRole == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? brandNavy : (isDark ? const Color(0xFF1E2836) : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? brandNavy : (isDark ? Colors.white24 : Colors.grey.shade400),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : (isDark ? Colors.white70 : brandNavy)),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : (isDark ? Colors.white70 : brandNavy),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, Color brandNavy, bool isDark, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? Colors.white54 : Colors.grey.shade500,
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: brandNavy, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? const Color(0xFF1E2836) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white24 : brandNavy, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white24 : brandNavy, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';

class CityStateItem {
  final String city;
  final String state;

  const CityStateItem(this.city, this.state);
}

const List<CityStateItem> kIndianCities = [
  CityStateItem('Mumbai', 'Maharashtra'),
  CityStateItem('Delhi', 'Delhi'),
  CityStateItem('Bengaluru', 'Karnataka'),
  CityStateItem('Hyderabad', 'Telangana'),
  CityStateItem('Chennai', 'Tamil Nadu'),
  CityStateItem('Kolkata', 'West Bengal'),
  CityStateItem('Ahmedabad', 'Gujarat'),
  CityStateItem('Pune', 'Maharashtra'),
  CityStateItem('Jaipur', 'Rajasthan'),
  CityStateItem('Lucknow', 'Uttar Pradesh'),
  CityStateItem('Chandigarh', 'Punjab/Haryana'),
  CityStateItem('Surat', 'Gujarat'),
  CityStateItem('Indore', 'Madhya Pradesh'),
  CityStateItem('Patna', 'Bihar'),
  CityStateItem('Bhopal', 'Madhya Pradesh'),
  CityStateItem('Nagpur', 'Maharashtra'),
  CityStateItem('Visakhapatnam', 'Andhra Pradesh'),
  CityStateItem('Vadodara', 'Gujarat'),
  CityStateItem('Coimbatore', 'Tamil Nadu'),
  CityStateItem('Kochi', 'Kerala'),
  CityStateItem('Guwahati', 'Assam'),
  CityStateItem('Bhubaneswar', 'Odisha'),
  CityStateItem('Dehradun', 'Uttarakhand'),
  CityStateItem('Ranchi', 'Jharkhand'),
  CityStateItem('Raipur', 'Chhattisgarh'),
  CityStateItem('Goa', 'Goa'),
  CityStateItem('Agra', 'Uttar Pradesh'),
  CityStateItem('Varanasi', 'Uttar Pradesh'),
  CityStateItem('Ludhiana', 'Punjab'),
  CityStateItem('Nashik', 'Maharashtra'),
];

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
  final TextEditingController _cityController = TextEditingController(text: 'Mumbai');
  final TextEditingController _stateController = TextEditingController(text: 'Maharashtra');
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'PLAYER';

  final RegExp _emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _organizationController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  void _showCitySearchSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const brandNavy = Color(0xFF003D68);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1A222D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = kIndianCities.where((item) {
              final q = searchQuery.toLowerCase();
              return item.city.toLowerCase().contains(q) || item.state.toLowerCase().contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select City & State',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (val) => setModalState(() => searchQuery = val),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Search city or state (e.g. Bengaluru, Delhi)...',
                      hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade500, fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, color: brandNavy),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF121820) : const Color(0xFFF0F4F8),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Mumbai', 'Delhi', 'Bengaluru', 'Hyderabad', 'Chennai', 'Kolkata', 'Pune'].map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            backgroundColor: _cityController.text == c ? brandNavy : (isDark ? Colors.white10 : Colors.grey.shade200),
                            labelStyle: TextStyle(color: _cityController.text == c ? Colors.white : (isDark ? Colors.white : brandNavy)),
                            onPressed: () {
                              final found = kIndianCities.firstWhere((element) => element.city == c);
                              setState(() {
                                _cityController.text = found.city;
                                _stateController.text = found.state;
                              });
                              Navigator.pop(ctx);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: filteredList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_off_rounded, size: 40, color: Colors.grey),
                                const SizedBox(height: 8),
                                Text(
                                  'No city matches "$searchQuery"',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _cityController.text = searchQuery;
                                      _stateController.text = 'India';
                                    });
                                    Navigator.pop(ctx);
                                  },
                                  child: Text('Use "$searchQuery" as Custom City'),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredList.length,
                            separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade200),
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              final isSelected = _cityController.text == item.city;
                              return ListTile(
                                leading: Icon(
                                  Icons.location_on_rounded,
                                  color: isSelected ? AppColors.primary : brandNavy,
                                ),
                                title: Text(
                                  item.city,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  item.state,
                                  style: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade600, fontSize: 12),
                                ),
                                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
                                onTap: () {
                                  setState(() {
                                    _cityController.text = item.city;
                                    _stateController.text = item.state;
                                  });
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Strict non-empty validation for ALL required fields
    if (name.isEmpty || email.isEmpty || phone.isEmpty || city.isEmpty || state.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All fields are mandatory. Please complete all required information.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'ORGANIZER' && _organizationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Organization Name is required for Organizers'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'COACH' && _specializationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Specialization is required for Coaches'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid Gmail / Email address (e.g. user@gmail.com)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{10}

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Full Name is required *' : null,
                    decoration: _inputDecoration('Full Name *', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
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
                    keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Mobile number is required *';
                      if (!RegExp(r'^[0-9]{10}
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name *', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization *', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'City is required *' : null,
                              decoration: _inputDecoration(
                                'City *',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'State is required *' : null,
                              decoration: _inputDecoration(
                                'State *',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Password is required *';
                      if (val.length < 8) return 'Minimum 8 characters required';
                      if (!_strongPasswordRegex.hasMatch(val)) {
                        return 'Must include Uppercase, Lowercase, Number & Special Char (e.g. Pass@123)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(
                      'Password',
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
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _buildPasswordCriterionChip('8+ Chars', _passwordController.text.length >= 8, isDark),
                        _buildPasswordCriterionChip('A-Z', _passwordController.text.contains(RegExp(r'[A-Z]')), isDark),
                        _buildPasswordCriterionChip('a-z', _passwordController.text.contains(RegExp(r'[a-z]')), isDark),
                        _buildPasswordCriterionChip('0-9', _passwordController.text.contains(RegExp(r'[0-9]')), isDark),
                        _buildPasswordCriterionChip('@#$%', _passwordController.text.contains(RegExp(r'[@$!%*?&_#^~+-=]')), isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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

  Widget _buildPasswordCriterionChip(String label, bool met, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: met ? AppColors.primaryGreen.withOpacity(0.15) : (isDark ? Colors.white10 : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: met ? AppColors.primaryGreen : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 12,
            color: met ? AppColors.primaryGreen : (isDark ? Colors.white38 : Colors.grey.shade600),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: met ? AppColors.primaryGreen : (isDark ? Colors.white54 : Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, Color brandNavy, bool isDark, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? Colors.white54 : Colors.grey.shade500,
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_strongPasswordRegex.hasMatch(password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 8 characters with Uppercase, Lowercase, Number & Special Character (e.g. Pass@123)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(val.trim())) return 'Enter a valid 10-digit mobile number';
                      return null;
                    },
                    decoration: _inputDecoration('Mobile Number (10 digits) *', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
);
  final RegExp _strongPasswordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_#^~+-=])[A-Za-z\d@$!%*?&_#^~+-=]{8,}

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _organizationController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  void _showCitySearchSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const brandNavy = Color(0xFF003D68);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1A222D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = kIndianCities.where((item) {
              final q = searchQuery.toLowerCase();
              return item.city.toLowerCase().contains(q) || item.state.toLowerCase().contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select City & State',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (val) => setModalState(() => searchQuery = val),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Search city or state (e.g. Bengaluru, Delhi)...',
                      hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade500, fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, color: brandNavy),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF121820) : const Color(0xFFF0F4F8),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Mumbai', 'Delhi', 'Bengaluru', 'Hyderabad', 'Chennai', 'Kolkata', 'Pune'].map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            backgroundColor: _cityController.text == c ? brandNavy : (isDark ? Colors.white10 : Colors.grey.shade200),
                            labelStyle: TextStyle(color: _cityController.text == c ? Colors.white : (isDark ? Colors.white : brandNavy)),
                            onPressed: () {
                              final found = kIndianCities.firstWhere((element) => element.city == c);
                              setState(() {
                                _cityController.text = found.city;
                                _stateController.text = found.state;
                              });
                              Navigator.pop(ctx);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: filteredList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_off_rounded, size: 40, color: Colors.grey),
                                const SizedBox(height: 8),
                                Text(
                                  'No city matches "$searchQuery"',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _cityController.text = searchQuery;
                                      _stateController.text = 'India';
                                    });
                                    Navigator.pop(ctx);
                                  },
                                  child: Text('Use "$searchQuery" as Custom City'),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredList.length,
                            separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade200),
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              final isSelected = _cityController.text == item.city;
                              return ListTile(
                                leading: Icon(
                                  Icons.location_on_rounded,
                                  color: isSelected ? AppColors.primary : brandNavy,
                                ),
                                title: Text(
                                  item.city,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  item.state,
                                  style: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade600, fontSize: 12),
                                ),
                                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
                                onTap: () {
                                  setState(() {
                                    _cityController.text = item.city;
                                    _stateController.text = item.state;
                                  });
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Strict non-empty validation for ALL required fields
    if (name.isEmpty || email.isEmpty || phone.isEmpty || city.isEmpty || state.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All fields are mandatory. Please complete all required information.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'ORGANIZER' && _organizationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Organization Name is required for Organizers'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'COACH' && _specializationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Specialization is required for Coaches'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid Gmail / Email address (e.g. user@gmail.com)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{10}

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Full Name is required *' : null,
                    decoration: _inputDecoration('Full Name *', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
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
                    keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Mobile number is required *';
                      if (!RegExp(r'^[0-9]{10}
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name *', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization *', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'City is required *' : null,
                              decoration: _inputDecoration(
                                'City *',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'State is required *' : null,
                              decoration: _inputDecoration(
                                'State *',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(val.trim())) return 'Enter a valid 10-digit mobile number';
                      return null;
                    },
                    decoration: _inputDecoration('Mobile Number (10 digits) *', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _organizationController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  void _showCitySearchSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const brandNavy = Color(0xFF003D68);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1A222D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = kIndianCities.where((item) {
              final q = searchQuery.toLowerCase();
              return item.city.toLowerCase().contains(q) || item.state.toLowerCase().contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select City & State',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (val) => setModalState(() => searchQuery = val),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Search city or state (e.g. Bengaluru, Delhi)...',
                      hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade500, fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, color: brandNavy),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF121820) : const Color(0xFFF0F4F8),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Mumbai', 'Delhi', 'Bengaluru', 'Hyderabad', 'Chennai', 'Kolkata', 'Pune'].map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            backgroundColor: _cityController.text == c ? brandNavy : (isDark ? Colors.white10 : Colors.grey.shade200),
                            labelStyle: TextStyle(color: _cityController.text == c ? Colors.white : (isDark ? Colors.white : brandNavy)),
                            onPressed: () {
                              final found = kIndianCities.firstWhere((element) => element.city == c);
                              setState(() {
                                _cityController.text = found.city;
                                _stateController.text = found.state;
                              });
                              Navigator.pop(ctx);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: filteredList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_off_rounded, size: 40, color: Colors.grey),
                                const SizedBox(height: 8),
                                Text(
                                  'No city matches "$searchQuery"',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _cityController.text = searchQuery;
                                      _stateController.text = 'India';
                                    });
                                    Navigator.pop(ctx);
                                  },
                                  child: Text('Use "$searchQuery" as Custom City'),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredList.length,
                            separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade200),
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              final isSelected = _cityController.text == item.city;
                              return ListTile(
                                leading: Icon(
                                  Icons.location_on_rounded,
                                  color: isSelected ? AppColors.primary : brandNavy,
                                ),
                                title: Text(
                                  item.city,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                subtitle: Text(
                                  item.state,
                                  style: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade600, fontSize: 12),
                                ),
                                trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
                                onTap: () {
                                  setState(() {
                                    _cityController.text = item.city;
                                    _stateController.text = item.state;
                                  });
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Strict non-empty validation for ALL required fields
    if (name.isEmpty || email.isEmpty || phone.isEmpty || city.isEmpty || state.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All fields are mandatory. Please complete all required information.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'ORGANIZER' && _organizationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Organization Name is required for Organizers'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == 'COACH' && _specializationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Specialization is required for Coaches'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid Gmail / Email address (e.g. user@gmail.com)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{10}

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Full Name is required *' : null,
                    decoration: _inputDecoration('Full Name *', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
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
                    keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Mobile number is required *';
                      if (!RegExp(r'^[0-9]{10}
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name *', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization *', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'City is required *' : null,
                              decoration: _inputDecoration(
                                'City *',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              validator: (val) => val == null || val.trim().isEmpty ? 'State is required *' : null,
                              decoration: _inputDecoration(
                                'State *',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(val.trim())) return 'Enter a valid 10-digit mobile number';
                      return null;
                    },
                    decoration: _inputDecoration('Mobile Number (10 digits) *', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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
).hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).sendOtp(phone);

    if (success && mounted) {
      await ref.read(authNotifierProvider.notifier).completeProfile(
            name: name,
            city: city,
            stateName: state,
            roles: [],
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Welcome to Playxera.'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.home);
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Join the ultimate sports platform',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Select Role',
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
                      const SizedBox(width: 8),
                      _buildRoleChip('ORGANIZER', 'Organizer', Icons.event_available_rounded, brandNavy, isDark),
                      const SizedBox(width: 8),
                      _buildRoleChip('COACH', 'Coach', Icons.sports_rounded, brandNavy, isDark),
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter full name' : null,
                    decoration: _inputDecoration('Full Name', Icons.person_outline, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_emailRegex.hasMatch(val.trim())) {
                        return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                      }
                      return null;
                    },
                    decoration: _inputDecoration('Email Address (e.g. user@gmail.com)', Icons.email_outlined, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter mobile number' : null,
                    decoration: _inputDecoration('Mobile Number', Icons.phone_android_rounded, brandNavy, isDark),
                  ),
                  const SizedBox(height: 14),

                  if (_selectedRole == 'ORGANIZER') ...[
                    TextFormField(
                      controller: _organizationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter organization name' : null,
                      decoration: _inputDecoration('Organization Name', Icons.business_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_selectedRole == 'COACH') ...[
                    TextFormField(
                      controller: _specializationController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter specialization (e.g. Cricket)' : null,
                      decoration: _inputDecoration('Specialization', Icons.workspace_premium_rounded, brandNavy, isDark),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _cityController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'City',
                                Icons.location_city_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showCitySearchSheet,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _stateController,
                              readOnly: true,
                              decoration: _inputDecoration(
                                'State',
                                Icons.map_rounded,
                                brandNavy,
                                isDark,
                                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, color: brandNavy),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (val) => val == null || val.trim().length < 6 ? 'Password must be at least 6 characters' : null,
                    decoration: _inputDecoration(
                      'Password',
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
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please confirm password' : null,
                    decoration: _inputDecoration(
                      'Confirm Password',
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
                              children: const [
                                Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'CREATE ACCOUNT',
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
                        'Already have an account? ',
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
                        child: const Text(
                          'LOG IN',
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
                style: TextStyle(
                  fontSize: 11,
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
        fontSize: 14,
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

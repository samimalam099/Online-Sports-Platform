import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';

import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/phone_input_field.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isEmailMode = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) return;

    final phone = _phoneController.text.trim();
    final success =
        await ref.read(authNotifierProvider.notifier).sendOtp(phone);
    if (success && mounted) {
      context.push(AppRoutes.otp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is Authenticating;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.gapXl,
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.sports_soccer_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                AppSpacing.gapLg,
                Text(
                  'Welcome to Sports Platform',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  'Enter your mobile number to receive a 6-digit OTP verification code.',
                  style: theme.textTheme.bodyMedium,
                ),
                AppSpacing.gapXl,
                if (authState is AuthError) ...[
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.insetAllMd,
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error.withAlpha(100)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error),
                        AppSpacing.gapSm,
                        Expanded(
                          child: Text(
                            authState.message,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (!_isEmailMode) ...[
                  PhoneInputField(
                    controller: _phoneController,
                  ),
                ] else ...[
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'player@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ],
                AppSpacing.gapLg,
                AppButton(
                  width: double.infinity,
                  text: 'Continue',
                  isLoading: isLoading,
                  onPressed: _handleContinue,
                ),
                AppSpacing.gapLg,
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('OR', style: theme.textTheme.bodySmall),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                AppSpacing.gapLg,
                AppButton(
                  width: double.infinity,
                  text: 'Continue with Google',
                  variant: AppButtonVariant.outlined,
                  prefixIcon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Google Sign-In integration ready for authentication provider setup.'),
                      ),
                    );
                  },
                ),
                AppSpacing.gapLg,
                Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _isEmailMode = !_isEmailMode;
                      });
                    },
                    child: Text(
                      _isEmailMode
                          ? 'Use Mobile Number Instead'
                          : 'Use Email Authentication Architecture',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

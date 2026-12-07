import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/google_sign_in_web_button.dart';

import '../../../../core/localization/app_localizations.dart';
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _emailLoginInProgress = false;

  final RegExp _emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      ref.read(authNotifierProvider.notifier).ensureGoogleSignInInitialized();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).resetError();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateToUserDashboard() {
    final authState = ref.read(authNotifierProvider);
    if (authState is Authenticated) {
      switch (authState.activeRole) {
        case UserRole.coach:
          context.go(AppRoutes.coachDashboard);
          break;
        case UserRole.admin:
          context.go(AppRoutes.admin);
          break;
        case UserRole.organizer:
          context.go(AppRoutes.organizerDashboard);
          break;
        case UserRole.academyOwner:
          context.go(AppRoutes.academyDashboard);
          break;
        case UserRole.groundOwner:
          context.go(AppRoutes.groundOwnerDashboard);
          break;
        case UserRole.seller:
          context.go(AppRoutes.sellerDashboard);
          break;
        case UserRole.player:
        case UserRole.captain:
        default:
          context.go(AppRoutes.home);
      }
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (email.isEmpty || password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Both Email Address and Password are required.')),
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

      _emailLoginInProgress = true;
      try {
        final success = await ref.read(authNotifierProvider.notifier).loginWithEmail(
              email: email.toLowerCase(),
              password: password,
            );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('Login successful! Welcome back to Playxera.')),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          _navigateToUserDashboard();
        } else if (mounted) {
          final authState = ref.read(authNotifierProvider);
          final errText = authState is AuthError ? authState.message : 'Invalid Email Address or Password. Access Denied.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errText),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        _emailLoginInProgress = false;
      }
  }

  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(ctx.tr('Password Reset Unavailable')),
        content: Text(ctx.tr(
            'Email password reset links are not enabled yet. Please sign in using Mobile OTP or Google Sign-In, or contact support for account recovery.')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003D68),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.tr('OK'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMobileOtpLogin() async {
    final phoneCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool sending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (stCtx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(stCtx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stCtx.tr('Login with Mobile OTP'),
                  style: Theme.of(stCtx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  stCtx.tr(
                      'Enter your registered 10-digit mobile number. Works for all roles (Player, Coach, Owner, Organizer, Seller, Admin).'),
                  style: Theme.of(stCtx).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: InputDecoration(
                    labelText: stCtx.tr('Mobile Number'),
                    prefixText: '+91 ',
                    border: const OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (val) {
                    final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.length != 10) {
                      return stCtx.tr('Enter a valid 10-digit mobile number');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003D68),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: sending
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            final phone = phoneCtrl.text
                                .replaceAll(RegExp(r'\D'), '');
                            setSheetState(() => sending = true);
                            final ok = await ref
                                .read(authNotifierProvider.notifier)
                                .sendOtp(phone);
                            if (!stCtx.mounted || !mounted) return;
                            setSheetState(() => sending = false);
                            if (ok) {
                              Navigator.of(sheetCtx).pop();
                              context.push(AppRoutes.otp, extra: phone);
                            } else {
                              final authState = ref.read(authNotifierProvider);
                              final err = authState is AuthError
                                  ? authState.message
                                  : stCtx.tr('Failed to send OTP.');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                    child: sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(stCtx.tr('Send OTP')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is Authenticating;
    final currentLocale = ref.watch(localeProvider);

    if (kIsWeb) {
      ref.listen<AuthState>(authNotifierProvider, (prev, next) {
        if (_emailLoginInProgress || !mounted) return;
        if (next is Authenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('Google Sign-In successful! Welcome to Playxera.')),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          _navigateToUserDashboard();
        } else if (prev is Authenticating && next is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      });
    }

    const brandNavy = Color(0xFF003D68);
    const bgCream = Color(0xFFFAF7F0);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121820) : bgCream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  // App Brand Logo & Name Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/app_icon.png',
                        height: 54,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                      Transform.translate(
                        offset: const Offset(-2, 0),
                        child: Text(
                          'PLAYXERA',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white : brandNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // Welcome Title
                  Text(
                    context.tr('Welcome'),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : brandNavy,
                    ),
                  ),
                  const SizedBox(height: 28),

                  if (authState is AuthError) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              authState.message,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              ref.read(authNotifierProvider.notifier).resetError();
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(4.0),
                              child: Icon(Icons.close_rounded, color: AppColors.error, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your email address *';
                        }
                        if (!_emailRegex.hasMatch(val.trim())) {
                          return 'Please enter a valid Gmail / Email address (e.g. user@gmail.com)';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: context.tr('Email Address (e.g. user@gmail.com) *'),
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white54 : Colors.grey.shade500,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(Icons.email_outlined, color: brandNavy),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF1E2836) : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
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
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter your password *';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: context.tr('Password *'),
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white54 : Colors.grey.shade500,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(Icons.lock_outlined, color: brandNavy),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: brandNavy,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF1E2836) : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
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
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Forgot Password?
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _handleForgotPassword,
                        child: Text(
                          context.tr('Forgot Password?'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.primary : brandNavy,
                          ),
                        ),
                      ),
                    ),


                  const SizedBox(height: 28),

                  // Action Buttons Row: [ SIGN UP ]  [ LOG IN ]
                  Row(
                    children: [
                      // Sign Up Button
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: isDark ? Colors.white70 : brandNavy, width: 1.8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            onPressed: () {
                              context.push(AppRoutes.signUp);
                            },
                            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18, color: brandNavy),
                            label: Text(
                              context.tr('SIGN UP'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: brandNavy,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Log In Button
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandNavy,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: isLoading ? null : _handleLogin,
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.login_rounded, size: 18, color: Colors.white),
                                      SizedBox(width: 6),
                                      Text(
                                        context.tr('LOG IN'),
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
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // OR Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade400)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          context.tr('OR'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade400)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Mobile OTP Login Button (all roles)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: const BorderSide(color: Color(0xFF003D68)),
                      ),
                      onPressed: _handleMobileOtpLogin,
                      icon: const Icon(Icons.sms_outlined, color: Color(0xFF003D68)),
                      label: Text(
                        context.tr('Login with Mobile OTP'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF003D68),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Google Login Button (official GIS button on Web; native Sign-In button on mobile)
                  if (kIsWeb)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final targetWidth =
                            constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
                        return Center(
                          child: SizedBox(
                            height: 48,
                            child: buildGoogleSignInWebButton(
                              minimumWidth: targetWidth.clamp(200.0, 400.0),
                              locale: currentLocale.languageCode,
                            ),
                          ),
                        );
                      },
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      onPressed: () async {
                        final success = await ref
                            .read(authNotifierProvider.notifier)
                            .loginWithGoogle();
                        if (!mounted) return;
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Google Sign-In successful! Welcome to Playxera.')),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                          _navigateToUserDashboard();
                        } else {
                          final authState = ref.read(authNotifierProvider);
                          if (authState is AuthError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(authState.message),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        }
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Text(
                              'G',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              context.tr('Continue with Google'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E2836),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                            color: Color(0xFF1E2836),
                          ),
                        ],
                      ),
                    ),
                  ),


                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/otp_input_field.dart';

import '../../../../core/localization/app_localizations.dart';
class OtpVerificationPage extends ConsumerStatefulWidget {
  final String? phone;

  const OtpVerificationPage({super.key, this.phone});

  @override
  ConsumerState<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState extends ConsumerState<OtpVerificationPage> {
  String _enteredOtp = '';
  String _cachedPhone = '';
  int _secondsRemaining = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncPhone();
    _startResendTimer();
  }

  void _syncPhone() {
    if (widget.phone?.isNotEmpty == true) {
      _cachedPhone = widget.phone!;
    } else {
      final authState = ref.read(authNotifierProvider);
      if (authState is OtpSent && authState.phone.isNotEmpty) {
        _cachedPhone = authState.phone;
      }
    }
  }

  void _startResendTimer() {
    if (!mounted) return;
    setState(() => _secondsRemaining = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _maskPhone(String rawPhone) {
    if (rawPhone.length < 10) return rawPhone;
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final last4 = digits.substring(digits.length - 4);
      final first2 = digits.substring(0, 2);
      return '+91 $first2*** **$last4';
    }
    return rawPhone;
  }

  Future<void> _handleVerify() async {
    if (_enteredOtp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please enter a 6-digit OTP code.')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _syncPhone();
    final targetPhone = _cachedPhone;
    final success = await ref.read(authNotifierProvider.notifier).verifyOtp(
          phone: targetPhone,
          otp: _enteredOtp,
        );

    if (success && mounted) {
      final state = ref.read(authNotifierProvider);
      if (state is ProfileIncomplete) {
        context.go(AppRoutes.profileSetup);
      } else if (state is Authenticated) {
        switch (state.activeRole) {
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
          default:
            context.go(AppRoutes.home);
        }
      }
    } else if (mounted) {
      final state = ref.read(authNotifierProvider);
      if (state is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);
    if (widget.phone?.isNotEmpty == true) {
      _cachedPhone = widget.phone!;
    } else if (authState is OtpSent && authState.phone.isNotEmpty) {
      _cachedPhone = authState.phone;
    }
    final isLoading = authState is Authenticating;
    final activePhone = _cachedPhone;
    final displayPhone = activePhone.isNotEmpty ? _maskPhone(activePhone) : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Verify OTP')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Enter Verification Code'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.gapXs,
              Text(
                context.tr('A 6-digit OTP has been sent to {displayPhone}', {'displayPhone': '$displayPhone'}),
                style: theme.textTheme.bodyMedium,
              ),
              AppSpacing.gapLg,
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
                  child: Text(
                    authState.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
              OtpInputField(
                onCompleted: (otp) {
                  setState(() => _enteredOtp = otp);
                  _handleVerify();
                },
                onChanged: (otp) {
                  setState(() => _enteredOtp = otp);
                },
              ),
              AppSpacing.gapXl,
              AppButton(
                width: double.infinity,
                text: context.tr('Verify & Continue'),
                isLoading: isLoading,
                isDisabled: _enteredOtp.length != 6,
                onPressed: _handleVerify,
              ),
              AppSpacing.gapLg,
              Center(
                child: Column(
                  children: [
                    if (_secondsRemaining > 0)
                      Text(
                        'Resend OTP in 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.darkTextMuted,
                        ),
                      )
                    else
                      TextButton(
                        onPressed: activePhone.isEmpty
                            ? null
                            : () async {
                                _startResendTimer();
                                final ok = await ref
                                    .read(authNotifierProvider.notifier)
                                    .sendOtp(activePhone);
                                if (!mounted) return;
                                if (ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(context.tr('OTP resent successfully')),
                                      backgroundColor: AppColors.primaryGreen,
                                    ),
                                  );
                                }
                              },
                        child: Text(context.tr('Resend OTP Code')),
                      ),
                    AppSpacing.gapSm,
                    TextButton(
                      onPressed: () {
                        ref.read(authNotifierProvider.notifier).cancelOtpFlow();
                        context.go(AppRoutes.login);
                      },
                      child: Text(context.tr('Change Mobile Number')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

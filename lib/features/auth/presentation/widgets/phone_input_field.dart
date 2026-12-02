import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../utils/auth_validators.dart';

import '../../../../core/localization/app_localizations.dart';
class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      onChanged: onChanged,
      validator: AuthValidators.validatePhone,
      inputFormatters: [
        LengthLimitingTextInputFormatter(10),
        FilteringTextInputFormatter.digitsOnly,
      ],
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
      decoration: InputDecoration(
        labelText: context.tr('Mobile Number'),
        hintText: '9876543210',
        errorText: errorText,
        prefixIcon: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          margin: const EdgeInsets.only(right: AppSpacing.sm),
          decoration: const BoxDecoration(
            border: Border(
              right: BorderSide(color: AppColors.darkBorder, width: 1.0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🇮🇳',
                style: TextStyle(fontSize: 18),
              ),
              AppSpacing.gapXs,
              Text(
                '+91',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

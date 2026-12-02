import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentRegistrationConfirmationPage extends StatelessWidget {
  final String tournamentId;
  final String regId;

  const TournamentRegistrationConfirmationPage({
    super.key,
    required this.tournamentId,
    required this.regId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllLg,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon Animation / Checkmark
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 64,
                  color: AppColors.darkBackground,
                ),
              ),
              AppSpacing.gapLg,

              Text(
                context.tr('Registration Confirmed!'),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapSm,
              Text(
                context.tr('Your entry has been officially registered.'),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.lightTextMuted),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapLg,

              // Registration Pass Card
              AppCard(
                child: Column(
                  children: [
                    Text(context.tr('REGISTRATION ID'), style: AppTypography.caption),
                    AppSpacing.gapXs,
                    SelectableText(
                      regId,
                      style: AppTypography.h2.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.verified_rounded,
                                color: Colors.green),
                            AppSpacing.gapXs,
                            Text(context.tr('Payment Verified'),
                                style: AppTypography.caption),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(Icons.calendar_month_rounded,
                                color: AppColors.primary),
                            AppSpacing.gapXs,
                            Text(context.tr('Fixtures Set'), style: AppTypography.caption),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.gapXl,

              // Return Actions
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    context.go('/tournament/$tournamentId');
                  },
                  child: Text(
                    context.tr('View Tournament Details'),
                    style: TextStyle(
                      color: AppColors.darkBackground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              AppSpacing.gapSm,
              TextButton(
                onPressed: () {
                  context.go('/tournaments');
                },
                child: Text(context.tr('Back to Tournaments')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

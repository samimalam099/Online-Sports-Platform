import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/notification_providers.dart';

class PermissionExplanationPage extends ConsumerWidget {
  const PermissionExplanationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pushService = ref.watch(pushNotificationServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Access'),
      ),
      body: Padding(
        padding: AppSpacing.insetAllLg,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.notifications_active_rounded,
                  size: 48, color: Colors.white),
            ),
            AppSpacing.gapLg,
            Text(
              'Stay Updated with Live Sports',
              style: AppTypography.h1,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapSm,
            Text(
              'Enable notifications to receive real-time match scores, tournament schedule changes, coaching booking confirmations, order shipment tracking, and AI video analysis alerts.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapLg,
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          Icon(Icons.check_circle_outline, color: Colors.green),
                      title: Text('Live Match Score Updates'),
                    ),
                    ListTile(
                      leading:
                          Icon(Icons.check_circle_outline, color: Colors.green),
                      title: Text('Booking & Order Tracking Alerts'),
                    ),
                    ListTile(
                      leading:
                          Icon(Icons.check_circle_outline, color: Colors.green),
                      title: Text('Customizable Category Controls'),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapLg,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await pushService.requestPermission();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Allow Notifications'),
              ),
            ),
            AppSpacing.gapSm,
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Maybe Later'),
            ),
          ],
        ),
      ),
    );
  }
}

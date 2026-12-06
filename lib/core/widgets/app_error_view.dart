import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../errors/app_exception.dart';
import '../localization/app_localizations.dart';
import 'app_button.dart';

class AppErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  const AppErrorView({
    super.key,
    this.title = 'Something Went Wrong',
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
  });

  static String friendlyMessage(Object error) {
    if (error is AppException) return error.message;
    var text = error.toString().trim();
    text = text.replaceFirst(
      RegExp(
          r'^(Exception|NetworkError|ServerError|UnauthorizedError|ValidationError|NotFoundError|UnknownError):\s*'),
      '',
    );
    text = text
        .replaceAll(RegExp(r'\s*\(statusCode:\s*(?:null|\d+)\)$'), '')
        .trim();
    if (text.isEmpty ||
        text.contains('SocketException') ||
        text.contains('DioException') ||
        text.contains('HandshakeException') ||
        text.contains('ClientException')) {
      return 'Unable to connect. Please check your internet connection and try again.';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppSpacing.insetAllLg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppColors.error,
            ),
            AppSpacing.gapMd,
            Text(
              context.tr(title),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXs,
            Text(
              context.tr(friendlyMessage(message)),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              AppSpacing.gapLg,
              AppButton(
                text: context.tr('Try Again'),
                onPressed: onRetry,
                prefixIcon: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

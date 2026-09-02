import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';

extension SafeNavigationX on BuildContext {
  /// Safely pops the current screen if possible, or navigates back to [fallback] (defaulting to Home).
  void safePop({String fallback = AppRoutes.home}) {
    try {
      if (canPop()) {
        pop();
        return;
      }
    } catch (_) {}

    if (Navigator.of(this).canPop()) {
      Navigator.of(this).pop();
    } else {
      try {
        go(fallback);
      } catch (_) {}
    }
  }
}

class AppBackButton extends StatelessWidget {
  final Color? color;
  final Color? backgroundColor;
  final String fallbackRoute;
  final VoidCallback? onPressed;
  final bool forceShow;

  const AppBackButton({
    super.key,
    this.color,
    this.backgroundColor,
    this.fallbackRoute = AppRoutes.home,
    this.onPressed,
    this.forceShow = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    bool canPopScreen = false;
    try {
      canPopScreen = context.canPop();
    } catch (_) {
      canPopScreen = Navigator.of(context).canPop();
    }

    // If pop isn't possible and forceShow is false, don't show
    if (!canPopScreen && !forceShow) {
      return const SizedBox.shrink();
    }

    final defaultBg = isDark
        ? AppColors.darkSurfaceVariant.withAlpha(180)
        : Colors.grey.shade200;
    final defaultIconColor = color ?? (isDark ? Colors.white : Colors.black87);

    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: Material(
        color: backgroundColor ?? defaultBg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Tooltip(
          message: 'Back',
          child: InkWell(
            onTap: () {
              if (onPressed != null) {
                onPressed!();
              } else {
                context.safePop(fallback: fallbackRoute);
              }
            },
            child: Container(
              alignment: Alignment.center,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: defaultIconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

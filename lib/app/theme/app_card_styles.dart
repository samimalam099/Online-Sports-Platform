import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_radius.dart';

abstract class AppCardStyles {
  static CardThemeData cardTheme({required bool isDark}) {
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return CardThemeData(
      color: bg,
      elevation: isDark ? 0 : 2,
      shadowColor: Colors.black.withAlpha(20),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderMd,
        side: BorderSide(color: borderColor, width: 1.0),
      ),
      margin: EdgeInsets.zero,
    );
  }
}

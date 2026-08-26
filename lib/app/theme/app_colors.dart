import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF00E676); // Electric Emerald
  static const Color primaryVariant = Color(0xFF00C853);
  static const Color secondary = Color(0xFF06B6D4); // Cyber Cyan
  static const Color secondaryVariant = Color(0xFF0891B2);
  static const Color accent = Color(0xFF8B5CF6); // Neon Violet

  // Dark Theme Neutral Colors
  static const Color darkBackground = Color(0xFF0F172A); // Midnight Obsidian
  static const Color darkSurface = Color(0xFF1E293B); // Charcoal Slate
  static const Color darkSurfaceVariant = Color(0xFF334155); // Dark Steel
  static const Color darkBorder = Color(0xFF475569);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light Theme Neutral Colors
  static const Color lightBackground = Color(0xFFF8FAFC); // Off-White
  static const Color lightSurface = Color(0xFFFFFFFF); // Pure White
  static const Color lightSurfaceVariant =
      Color(0xFFF1F5F9); // Light Gray Slate
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Semantic Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Common Semantic Aliases
  static const Color surface = lightSurface;
  static const Color border = lightBorder;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color surfaceContainerHigh = lightSurfaceVariant;

  // Utility Overlays
  static const Color overlayDark = Color(0x99000000);
  static const Color transparent = Colors.transparent;
}

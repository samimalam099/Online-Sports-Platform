import 'package:flutter/material.dart';

abstract class AppColors {
  // Primary Color Palette (Sportzon Design System Official)
  static const Color primary =
      Color(0xFF0E395B); // #0E395B Deep Navy (Primary Brand)
  static const Color deepNavy = Color(0xFF0E395B);
  static const Color secondary =
      Color(0xFF0A557D); // #0A557D Secondary Blue (Brand Secondary)
  static const Color secondaryBlue = Color(0xFF0A557D);
  static const Color sportsBlue =
      Color(0xFF076D98); // #076D98 Sports Blue (Accent Blue)
  static const Color accent =
      Color(0xFF16A34A); // #16A34A Primary Green (Action / Success)
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color sportGreen =
      Color(0xFF22C55E); // #22C55E Sport Green (Active / Highlight)
  static const Color darkText =
      Color(0xFF0F172A); // #0F172A Dark Text (Primary Text)

  // Dark Theme Neutral Colors
  static const Color darkBackground = Color(0xFF071422);
  static const Color darkSurface = Color(0xFF0E395B);
  static const Color darkSurfaceVariant = Color(0xFF0A557D);
  static const Color darkSurfaceContainer = Color(0xFF0A557D);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF94A3BB);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light Theme Neutral Colors (Sportzon Official)
  static const Color lightBackground =
      Color(0xFFF7F9FC); // #F7F9FC Background (Primary)
  static const Color lightSurface =
      Color(0xFFFFFFFF); // #FFFFFF White (Card / Surface)
  static const Color lightSurfaceVariant =
      Color(0xFFF1F5F9); // #F1F5F9 Light Surface
  static const Color lightBorder =
      Color(0xFFE2E8F0); // #E2E8F0 Soft Gray (Divider / Border)
  static const Color lightTextPrimary =
      Color(0xFF0F172A); // #0F172A Dark Text (Primary Text)
  static const Color lightTextSecondary =
      Color(0xFF64748B); // #64748B Secondary Text (Body Text)
  static const Color lightTextMuted =
      Color(0xFF94A3BB); // #94A3BB Disabled Text

  // Status Colors (Sportzon Official)
  static const Color success = Color(0xFF16A34A); // #16A34A Success (Available)
  static const Color warning = Color(0xFFF59E0B); // #F59E0B Warning (Pending)
  static const Color error = Color(0xFFDC2626); // #DC2626 Error (Cancelled)
  static const Color info = Color(0xFF0A557D); // #0A557D Info (Information)
  static const Color upcoming = Color(0xFF885CF6); // #885CF6 Upcoming
  static const Color offline = Color(0xFF6B7280); // #6B7280 Offline / Inactive

  // Sport Category Accents
  static const Color cricket = Color(0xFF16A34A);
  static const Color football = Color(0xFF0A557D);
  static const Color tennis = Color(0xFF84CC16);
  static const Color badminton = Color(0xFF9333EA);
  static const Color basketball = Color(0xFFEA580C);
  static const Color swimming = Color(0xFF06B6D4);
  static const Color running = Color(0xFFDC2626);

  // Common Semantic Aliases
  static const Color surface = lightSurface;
  static const Color border = lightBorder;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color surfaceContainerHigh = lightSurfaceVariant;

  // Primary Gradient (Deep Navy -> Secondary Blue -> Sport Green)
  static const Gradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF0E395B), // Deep Navy
      Color(0xFF0A557D), // Secondary Blue
      Color(0xFF22C55E), // Sport Green
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Utility Overlays
  static const Color overlayDark = Color(0x99000000);
  static const Color transparent = Colors.transparent;
}

import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class AdminStatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const AdminStatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11.0,
  });

  ({String label, Color color, IconData icon}) _resolveMetadata(String status) {
    final s = status.toUpperCase().trim();

    if (s.contains('PENDING') || s.contains('REVIEW')) {
      return (
        label: 'Pending Review',
        color: Colors.amber.shade700,
        icon: Icons.hourglass_top_rounded,
      );
    }
    if (s.contains('VERIFIED') || s.contains('APPROVED') || s.contains('SUCCESS') || s.contains('DELIVERED') || s.contains('CONFIRMED')) {
      return (
        label: 'Verified',
        color: AppColors.primaryGreen,
        icon: Icons.check_circle_rounded,
      );
    }
    if (s.contains('REJECT') || s.contains('FAILED') || s.contains('CANCEL') || s.contains('SUSPEND')) {
      return (
        label: 'Suspended / Rejected',
        color: AppColors.error,
        icon: Icons.cancel_rounded,
      );
    }
    if (s.contains('SHIPPED') || s.contains('DISPATCH')) {
      return (
        label: 'Shipped',
        color: AppColors.secondaryBlue,
        icon: Icons.local_shipping_rounded,
      );
    }
    if (s.contains('CRICKET')) {
      return (
        label: 'Cricket Pitch',
        color: AppColors.primary,
        icon: Icons.sports_cricket_rounded,
      );
    }
    if (s.contains('FOOTBALL')) {
      return (
        label: 'Football Turf',
        color: AppColors.primaryGreen,
        icon: Icons.sports_soccer_rounded,
      );
    }
    if (s.contains('BADMINTON') || s.contains('TENNIS')) {
      return (
        label: 'Court Venue',
        color: Colors.purple.shade700,
        icon: Icons.sports_tennis_rounded,
      );
    }

    return (
      label: s.replaceAll('_', ' '),
      color: Colors.grey.shade700,
      icon: Icons.info_outline_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final meta = _resolveMetadata(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: meta.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: fontSize + 2, color: meta.color),
          const SizedBox(width: 4),
          Text(
            meta.label,
            style: TextStyle(
              color: meta.color,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

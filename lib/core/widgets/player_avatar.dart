import 'dart:convert';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../utils/image_url_helper.dart';

/// Shared circular player avatar supporting base64 data URIs, network URLs,
/// relative backend paths, and clean initials fallback.
class PlayerAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double radius;

  const PlayerAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 14,
  });

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ImageProvider? _resolveProvider() {
    final raw = (imageUrl ?? '').trim();
    if (raw.isEmpty) return null;
    if (raw.startsWith('data:image')) {
      final comma = raw.indexOf(',');
      if (comma > -1) {
        try {
          return MemoryImage(base64Decode(raw.substring(comma + 1)));
        } catch (_) {
          return null;
        }
      }
      return null;
    }
    final resolved = ImageUrlHelper.normalize(raw);
    if (resolved.isEmpty) return null;
    return NetworkImage(resolved);
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveProvider();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary.withAlpha(28),
      backgroundImage: provider,
      onBackgroundImageError: provider == null ? null : (_, __) {},
      child: provider == null
          ? Text(
              _initials(name),
              style: TextStyle(
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            )
          : null,
    );
  }
}

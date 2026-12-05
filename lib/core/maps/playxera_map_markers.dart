import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../app/theme/app_colors.dart';

abstract class PlayxeraMapMarkers {
  /// Ride-Hailing User Location Marker (Ola / Uber / Rapido style blue pulsing dot)
  static Marker userLocationMarker({
    required LatLng position,
    double heading = 0.0,
  }) {
    return Marker(
      point: position,
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer subtle pulse ring
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.2),
            ),
          ),
          // White outer border ring
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          // Center blue GPS dot
          Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Ride-Hailing Destination Ground Marker (Stadium / Sport pin with floating label)
  static Marker destinationGroundMarker({
    required LatLng position,
    required String title,
    String? subtitle,
    IconData icon = Icons.sports_soccer_rounded,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return Marker(
      point: position,
      width: isSelected ? 160 : 50,
      height: isSelected ? 76 : 56,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                  ],
                ),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            // Pin Body
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE53935), Color(0xFFC62828)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Ground Owner Pin-Drop Selector Marker (For Add / Edit Ground Page)
  static Marker locationPickerMarker({
    required LatLng position,
    String? coordinatesText,
  }) {
    return Marker(
      point: position,
      width: 140,
      height: 80,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (coordinatesText != null && coordinatesText.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                coordinatesText,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 42,
            shadows: [
              Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
            ],
          ),
        ],
      ),
    );
  }

  static Marker groundMarker({
    required LatLng point,
    required String title,
    String? subtitle,
    IconData icon = Icons.sports_soccer_rounded,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return destinationGroundMarker(
      position: point,
      title: title,
      subtitle: subtitle,
      icon: icon,
      onTap: onTap,
      isSelected: isSelected,
    );
  }
}

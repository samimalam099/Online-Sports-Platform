import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';
import '../providers/sports_place_providers.dart';

class MapViewWidget extends ConsumerStatefulWidget {
  final List<SportsPlace> places;

  const MapViewWidget({
    super.key,
    required this.places,
  });

  @override
  ConsumerState<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends ConsumerState<MapViewWidget> {
  final MapController _mapController = MapController();

  static const LatLng _initialCenter = LatLng(26.9124, 75.7873);

  Color _getColorForType(PlaceType type) {
    switch (type) {
      case PlaceType.academy:
        return AppColors.success;
      case PlaceType.ground:
        return AppColors.secondary;
      case PlaceType.coach:
        return AppColors.accent;
      case PlaceType.all:
        return AppColors.primary;
    }
  }

  IconData _getIconForType(PlaceType type) {
    switch (type) {
      case PlaceType.academy:
        return Icons.school_rounded;
      case PlaceType.ground:
        return Icons.sports_soccer_rounded;
      case PlaceType.coach:
        return Icons.person_rounded;
      case PlaceType.all:
        return Icons.location_on_rounded;
    }
  }

  List<Marker> _buildMarkers() {
    return widget.places.map((place) {
      final color = _getColorForType(place.type);
      return Marker(
        point: LatLng(place.latitude, place.longitude),
        width: 44,
        height: 44,
        child: GestureDetector(
          onTap: () {
            ref.read(selectedPlaceProvider.notifier).state = place;
          },
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              _getIconForType(place.type),
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.places.isNotEmpty
        ? LatLng(widget.places.first.latitude, widget.places.first.longitude)
        : _initialCenter;

    return PlayxeraUnifiedMap(
      controller: _mapController,
      initialCenter: center,
      initialZoom: 13.0,
      markers: _buildMarkers(),
      showControls: true,
      showLayerToggle: true,
      onRecenterUser: () {
        if (widget.places.isNotEmpty) {
          _mapController.move(
            LatLng(widget.places.first.latitude, widget.places.first.longitude),
            13.5,
          );
        } else {
          _mapController.move(_initialCenter, 13.0);
        }
      },
    );
  }
}

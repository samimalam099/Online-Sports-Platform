import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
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
              place.type == PlaceType.academy
                  ? Icons.school_rounded
                  : place.type == PlaceType.ground
                      ? Icons.sports_soccer_rounded
                      : place.type == PlaceType.coach
                          ? Icons.person_rounded
                          : Icons.location_on_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      );
    }).toList();
  }

  void _recenterMap() {
    if (widget.places.isNotEmpty) {
      final first = widget.places.first;
      _mapController.move(
        LatLng(first.latitude, first.longitude),
        13.5,
      );
    } else {
      _mapController.move(_initialCenter, 13.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: const MapOptions(
            initialCenter: _initialCenter,
            initialZoom: 13.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.sports_platform',
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                  onTap: () {},
                ),
              ],
            ),
            MarkerLayer(
              markers: _buildMarkers(),
            ),
          ],
        ),

        // Floating Recenter Button
        Positioned(
          right: 16,
          bottom: 24,
          child: FloatingActionButton.small(
            heroTag: 'recenter_map',
            backgroundColor: Theme.of(context).cardTheme.color,
            foregroundColor: AppColors.primary,
            onPressed: _recenterMap,
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

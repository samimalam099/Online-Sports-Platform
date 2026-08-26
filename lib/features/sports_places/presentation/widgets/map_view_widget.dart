import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
  GoogleMapController? _mapController;

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(26.9124, 75.7873),
    zoom: 13.0,
  );

  double _getHueForType(PlaceType type) {
    switch (type) {
      case PlaceType.academy:
        return BitmapDescriptor.hueGreen;
      case PlaceType.ground:
        return BitmapDescriptor.hueCyan;
      case PlaceType.coach:
        return BitmapDescriptor.hueViolet;
      case PlaceType.all:
        return BitmapDescriptor.hueAzure;
    }
  }

  Set<Marker> _buildMarkers() {
    return widget.places.map((place) {
      return Marker(
        markerId: MarkerId(place.id),
        position: LatLng(place.latitude, place.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(_getHueForType(place.type)),
        infoWindow: InfoWindow(
          title: place.name,
          snippet: '${place.type.displayName} • ${place.rating}★',
        ),
        onTap: () {
          ref.read(selectedPlaceProvider.notifier).state = place;
        },
      );
    }).toSet();
  }

  void _recenterMap() {
    if (_mapController != null && widget.places.isNotEmpty) {
      final first = widget.places.first;
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(first.latitude, first.longitude),
          13.5,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: _initialCamera,
          onMapCreated: (controller) => _mapController = controller,
          markers: _buildMarkers(),
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          compassEnabled: true,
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

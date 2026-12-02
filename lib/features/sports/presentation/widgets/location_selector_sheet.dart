import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/india_locations_data.dart';
import '../../../../core/services/location_service.dart';
import '../providers/location_provider.dart';

import '../../../../core/localization/app_localizations.dart';
class LocationSelectorSheet extends ConsumerStatefulWidget {
  const LocationSelectorSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LocationSelectorSheet(),
    );
  }

  @override
  ConsumerState<LocationSelectorSheet> createState() =>
      _LocationSelectorSheetState();
}

class _LocationSelectorSheetState extends ConsumerState<LocationSelectorSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  static const List<({String city, String state, double lat, double lng})>
      _topCities = [
    (city: 'Jaipur', state: 'Rajasthan', lat: 26.9124, lng: 75.7873),
    (city: 'Ahmedabad', state: 'Gujarat', lat: 23.0225, lng: 72.5714),
    (city: 'Patna', state: 'Bihar', lat: 25.5941, lng: 85.1376),
    (city: 'Delhi', state: 'Delhi', lat: 28.6139, lng: 77.2090),
    (city: 'Mumbai', state: 'Maharashtra', lat: 19.0760, lng: 72.8777),
    (city: 'Bengaluru', state: 'Karnataka', lat: 12.9716, lng: 77.5946),
    (city: 'Pune', state: 'Maharashtra', lat: 18.5204, lng: 73.8567),
    (city: 'Hyderabad', state: 'Telangana', lat: 17.3850, lng: 78.4867),
    (city: 'Kolkata', state: 'West Bengal', lat: 22.5726, lng: 88.3639),
    (city: 'Lucknow', state: 'Uttar Pradesh', lat: 26.8467, lng: 80.9462),
    (city: 'Chandigarh', state: 'Chandigarh', lat: 30.7333, lng: 76.7794),
    (city: 'Indore', state: 'Madhya Pradesh', lat: 22.7196, lng: 75.8577),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _selectLocation({
    required String city,
    required String state,
    required double lat,
    required double lng,
  }) {
    ref.read(userLocationProvider.notifier).state = LocationData(
      city: city,
      state: state,
      latitude: lat,
      longitude: lng,
      isMock: false,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocation = ref.watch(locationProvider).asData?.value;

    List<({String district, String state, double lat, double lng})>
        searchResults = [];
    if (_searchQuery.trim().length >= 2) {
      final q = _searchQuery.trim().toLowerCase();
      IndiaLocationsData.statesAndDistricts.forEach((stateName, districts) {
        final stateCoords = IndiaLocationsData.stateCoordinates[stateName] ??
            (lat: 20.5937, lng: 78.9629);
        for (final d in districts) {
          if (d.toLowerCase().contains(q) || stateName.toLowerCase().contains(q)) {
            searchResults.add((
              district: d,
              state: stateName,
              lat: stateCoords.lat,
              lng: stateCoords.lng,
            ));
            if (searchResults.length >= 25) break;
          }
        }
      });
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(80),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('Select Your Location'),
                    style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: false,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: context.tr('Search city or district (e.g. Jaipur, Patna)...'),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),

            // Search Results or Popular Cities
            Expanded(
              child: _searchQuery.trim().length >= 2
                  ? searchResults.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text(
                              context.tr('No matching Indian city found for "{searchQuery}".\nTry another district or state.', {'searchQuery': '$_searchQuery'}),
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMedium
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: searchResults.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, i) {
                            final item = searchResults[i];
                            return ListTile(
                              leading: const Icon(Icons.location_city_rounded,
                                  color: AppColors.primary),
                              title: Text(item.district,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(item.state),
                              onTap: () => _selectLocation(
                                city: item.district,
                                state: item.state,
                                lat: item.lat,
                                lng: item.lng,
                              ),
                            );
                          },
                        )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // GPS Current Location Tile
                          InkWell(
                            onTap: () async {
                              final scaffold = ScaffoldMessenger.of(context);
                              scaffold.showSnackBar(
                                SnackBar(
                                  content: Text(context.tr('📍 Fetching real-time GPS location...')),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                              try {
                                final loc = await ref
                                    .read(locationServiceProvider)
                                    .getCurrentLocation();
                                _selectLocation(
                                  city: loc.city,
                                  state: loc.state,
                                  lat: loc.latitude ?? 26.9124,
                                  lng: loc.longitude ?? 75.7873,
                                );
                              } catch (_) {
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.primary.withAlpha(60)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.my_location_rounded,
                                      color: AppColors.primary, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.tr('Use Current Location'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          currentLocation != null
                                              ? context.tr('{displayName} (Detected)', {'displayName': '${currentLocation.displayName}'})
                                              : context.tr('Auto-detect via GPS'),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded,
                                      color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            context.tr('POPULAR SPORTS HUBS'),
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Popular Cities Grid
                          Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: _topCities.map((c) {
                              final isSelected = currentLocation?.city
                                      .toLowerCase() ==
                                  c.city.toLowerCase();
                              return ActionChip(
                                avatar: Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.location_on_outlined,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                                label: Text(
                                  c.city,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                backgroundColor: isSelected
                                    ? AppColors.primary
                                    : AppColors.surfaceContainerHigh,
                                onPressed: () => _selectLocation(
                                  city: c.city,
                                  state: c.state,
                                  lat: c.lat,
                                  lng: c.lng,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

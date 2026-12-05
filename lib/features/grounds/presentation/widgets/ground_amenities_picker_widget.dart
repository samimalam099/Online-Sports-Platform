import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class GroundAmenitiesPickerWidget extends StatelessWidget {
  final List<String> selectedAmenities;
  final ValueChanged<List<String>> onAmenitiesChanged;

  static const List<({String id, String label, IconData icon})>
      availableAmenities = [
    (id: 'floodlights', label: 'Floodlights', icon: Icons.light_mode_outlined),
    (id: 'parking', label: 'Parking', icon: Icons.local_parking_outlined),
    (id: 'drinking_water', label: 'Drinking Water', icon: Icons.water_drop_outlined),
    (id: 'washroom', label: 'Washroom', icon: Icons.wc_outlined),
    (id: 'changing_room', label: 'Changing Room', icon: Icons.door_sliding_outlined),
    (id: 'equipment_rental', label: 'Equipment Rental', icon: Icons.sports_tennis_outlined),
    (id: 'first_aid', label: 'First Aid', icon: Icons.medical_services_outlined),
    (id: 'canteen', label: 'Canteen / Cafe', icon: Icons.restaurant_outlined),
    (id: 'seating', label: 'Spectator Seating', icon: Icons.event_seat_outlined),
  ];

  const GroundAmenitiesPickerWidget({
    super.key,
    required this.selectedAmenities,
    required this.onAmenitiesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Venue Amenities & Facilities'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableAmenities.map((am) {
            final isSelected = selectedAmenities.contains(am.id);
            return FilterChip(
              avatar: Icon(
                am.icon,
                size: 16,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
              label: Text(context.tr(am.label)),
              selected: isSelected,
              onSelected: (val) {
                final updated = List<String>.from(selectedAmenities);
                if (val) {
                  updated.add(am.id);
                } else {
                  updated.remove(am.id);
                }
                onAmenitiesChanged(updated);
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.12),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.primary : null,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

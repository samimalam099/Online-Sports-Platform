import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../domain/entities/sports_venue.dart';
import '../providers/ground_providers.dart';

class AddEditGroundPage extends ConsumerStatefulWidget {
  final SportsVenue? initialVenue;

  const AddEditGroundPage({super.key, this.initialVenue});

  @override
  ConsumerState<AddEditGroundPage> createState() => _AddEditGroundPageState();
}

class _AddEditGroundPageState extends ConsumerState<AddEditGroundPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _pricePerHourController;
  late TextEditingController _weekendPriceController;
  late TextEditingController _peakHourPriceController;
  late TextEditingController _contactPhoneController;
  late TextEditingController _contactEmailController;
  late TextEditingController _openingTimeController;
  late TextEditingController _closingTimeController;
  late TextEditingController _imageUrlController;

  String _groundType = 'OUTDOOR';
  double _latitude = 19.0760;
  double _longitude = 72.8777;
  final MapController _mapController = MapController();

  final List<String> _allSports = [
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Table Tennis',
    'Pickleball',
  ];
  final Set<String> _selectedSports = {'Cricket', 'Football'};

  final List<String> _allFacilities = [
    'Lighting',
    'Parking',
    'Changing Room',
    'Washroom',
    'Drinking Water',
    'Turf Quality (3G/4G)',
    'Seating Arena',
    'Air Conditioning',
    'Locker Room',
    'First Aid',
  ];
  final Set<String> _selectedFacilities = {'Lighting', 'Parking', 'Changing Room'};

  final List<String> _allDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  final Set<String> _selectedDays = {'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'};

  final List<String> _images = [];
  bool _isSubmitting = false;
  bool _isFetchingLocation = false;

  Future<void> _useCurrentLocation() async {
    setState(() => _isFetchingLocation = true);

    try {
      final locService = ref.read(locationServiceProvider);
      final loc = await locService.getCurrentLocation();

      if (mounted) {
        setState(() {
          _latitude = loc.latitude ?? 19.0760;
          _longitude = loc.longitude ?? 72.8777;
          if (_cityController.text.trim().isEmpty || _cityController.text == 'Mumbai') {
            _cityController.text = loc.city;
          }
          if (_addressController.text.trim().isEmpty) {
            _addressController.text = 'Ground Location, ${loc.city}, ${loc.state}';
          }
          _isFetchingLocation = false;
        });

        _mapController.move(LatLng(_latitude, _longitude), 15.0);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📍 Map set to current GPS location: ${loc.city}, ${loc.state} (${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)})'),
            backgroundColor: AppColors.primaryGreen,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to detect GPS location: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final v = widget.initialVenue;
    _nameController = TextEditingController(text: v?.name ?? '');
    _descriptionController = TextEditingController(text: v?.description ?? '');
    _addressController = TextEditingController(text: v?.address ?? '');
    _cityController = TextEditingController(text: v?.city ?? 'Mumbai');
    _pricePerHourController = TextEditingController(
      text: v != null ? (v.startingPriceInPaise / 100).toStringAsFixed(0) : '500',
    );
    _weekendPriceController = TextEditingController(
      text: (v != null && v.weekendPriceInPaise != null) ? (v.weekendPriceInPaise! / 100).toStringAsFixed(0) : '650',
    );
    _peakHourPriceController = TextEditingController(
      text: (v != null && v.peakHourPriceInPaise != null) ? (v.peakHourPriceInPaise! / 100).toStringAsFixed(0) : '750',
    );
    _contactPhoneController = TextEditingController(text: v?.contactPhone ?? '+91 9876543210');
    _contactEmailController = TextEditingController(text: v?.contactEmail ?? '');
    _openingTimeController = TextEditingController(text: v?.operatingHours.openingTime ?? '06:00');
    _closingTimeController = TextEditingController(text: v?.operatingHours.closingTime ?? '23:00');
    _imageUrlController = TextEditingController();

    if (v != null) {
      _groundType = v.indoorOutdoor.name.toUpperCase();
      _latitude = v.latitude;
      _longitude = v.longitude;
      _selectedSports.addAll(v.sports);
      _selectedFacilities.addAll(v.facilities);
      _images.addAll(v.gallery);
    } else {
      _images.add('https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pricePerHourController.dispose();
    _weekendPriceController.dispose();
    _peakHourPriceController.dispose();
    _contactPhoneController.dispose();
    _contactEmailController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSports.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one supported sport.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      final payload = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'groundType': _groundType,
        'city': _cityController.text.trim(),
        'state': 'Maharashtra',
        'address': _addressController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
        'pricePerHour': double.tryParse(_pricePerHourController.text.trim()) ?? 500,
        'weekendPrice': double.tryParse(_weekendPriceController.text.trim()) ?? 650,
        'peakHourPrice': double.tryParse(_peakHourPriceController.text.trim()) ?? 750,
        'openingTime': _openingTimeController.text.trim(),
        'closingTime': _closingTimeController.text.trim(),
        'contactPhone': _contactPhoneController.text.trim(),
        'contactEmail': _contactEmailController.text.trim(),
        'sports': _selectedSports.toList(),
        'facilities': _selectedFacilities.toList(),
        'availableDays': _selectedDays.toList(),
        'images': _images,
      };

      if (widget.initialVenue != null) {
        await remoteDS.updateGround(widget.initialVenue!.id, payload);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ground updated successfully!')),
          );
        }
      } else {
        await remoteDS.registerGround(payload);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ground registered & submitted for Admin Verification!'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }

      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving ground: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialVenue != null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Ground Details' : 'Register New Ground'),
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Info Section
              _buildSectionHeader(Icons.sports_soccer, 'Basic Information'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Ground Name *',
                  hintText: 'e.g., Playxera Turf & Sports Arena',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter ground name' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _groundType,
                decoration: const InputDecoration(
                  labelText: 'Ground Type *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'OUTDOOR', child: Text('Outdoor Sports Turf')),
                  DropdownMenuItem(value: 'INDOOR', child: Text('Indoor Arena / Hall')),
                  DropdownMenuItem(value: 'STADIUM', child: Text('Stadium / Complex')),
                  DropdownMenuItem(value: 'BOX_CRICKET', child: Text('Box Cricket Turf')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _groundType = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ground Description',
                  hintText: 'Describe pitch dimensions, turf quality, floodlight setup, etc.',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),
              // Supported Sports Section
              _buildSectionHeader(Icons.sports, 'Supported Sports *'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSports.map((sport) {
                  final isSelected = _selectedSports.contains(sport);
                  return FilterChip(
                    label: Text(sport),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedSports.add(sport);
                        } else {
                          _selectedSports.remove(sport);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              // Address & Google Maps Location Selection
              _buildSectionHeader(Icons.map_outlined, 'Location & Google Maps GPS'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Full Street Address *',
                  hintText: 'e.g., Plot 42, Sector 18, Near Central Park',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter street address' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter city' : null,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Pin Point Location on Map (Tap/drag or detect GPS):',
                      style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isFetchingLocation ? null : _useCurrentLocation,
                    icon: _isFetchingLocation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(
                      _isFetchingLocation ? 'Detecting...' : 'Use Current Location',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 230,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.radiusMd,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(_latitude, _longitude),
                          initialZoom: 13.0,
                          onTap: (_, point) {
                            setState(() {
                              _latitude = point.latitude;
                              _longitude = point.longitude;
                            });
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.playxera.app',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(_latitude, _longitude),
                                width: 50,
                                height: 50,
                                child: const Icon(
                                  Icons.location_on,
                                  color: AppColors.error,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: AppColors.primary,
                          elevation: 3,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: _isFetchingLocation ? null : _useCurrentLocation,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _isFetchingLocation
                                      ? const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Icon(Icons.gps_fixed_rounded, color: Colors.white, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    _isFetchingLocation ? 'Locating...' : 'My GPS Location',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          color: Colors.black54,
                          child: Text(
                            'Lat: ${_latitude.toStringAsFixed(4)}, Lng: ${_longitude.toStringAsFixed(4)}',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              // Facilities Section
              _buildSectionHeader(Icons.checklist, 'Ground Facilities'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allFacilities.map((fac) {
                  final isSelected = _selectedFacilities.contains(fac);
                  return FilterChip(
                    label: Text(fac),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedFacilities.add(fac);
                        } else {
                          _selectedFacilities.remove(fac);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              // Pricing Section
              _buildSectionHeader(Icons.payments_outlined, 'Pricing & Slot Rates (INR / Hour)'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _pricePerHourController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Base Hourly Rate (₹) *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _weekendPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weekend Rate (₹)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _peakHourPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Peak Hour Rate (₹)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              // Timings & Available Days
              _buildSectionHeader(Icons.access_time, 'Operating Hours & Schedule'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _openingTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Opening Time *',
                        hintText: '06:00',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _closingTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Closing Time *',
                        hintText: '23:00',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Operating Days:',
                style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: _allDays.map((day) {
                  final isSelected = _selectedDays.contains(day);
                  return FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(day);
                        } else {
                          _selectedDays.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              // Contact Information
              _buildSectionHeader(Icons.contact_phone_outlined, 'Contact Information'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact Phone Number *',
                  hintText: '+919876543210',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter phone number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Contact Email',
                  hintText: 'owner@ground.com',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),
              // Ground Images
              _buildSectionHeader(Icons.image_outlined, 'Ground Images'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Image URL',
                        hintText: 'https://example.com/ground.jpg',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final url = _imageUrlController.text.trim();
                      if (url.isNotEmpty) {
                        setState(() {
                          _images.add(url);
                          _imageUrlController.clear();
                        });
                      }
                    },
                    child: const Text('Add Image'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_images.isNotEmpty)
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: AppRadius.radiusSm,
                            child: Image.network(
                              _images[idx],
                              width: 120,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 120,
                                height: 90,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () => setState(() => _images.removeAt(idx)),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

              const SizedBox(height: 32),
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
                  ),
                  onPressed: _isSubmitting ? null : _submitForm,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _isSubmitting
                        ? 'Submitting...'
                        : (isEditing ? 'Save Changes' : 'Submit Ground for Verification'),
                    style: AppTypography.subtitle1.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

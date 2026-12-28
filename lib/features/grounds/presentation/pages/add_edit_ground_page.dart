import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/india_locations_data.dart';
import '../../../../core/maps/playxera_map_markers.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../../../core/widgets/location_autocomplete_field.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../domain/entities/sports_venue.dart';
import '../providers/ground_providers.dart';
import '../../../partner_dashboards/presentation/providers/business_owner_providers.dart';
import '../widgets/ground_basic_info_form.dart';
import '../widgets/ground_amenities_picker_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class AddEditGroundPage extends ConsumerStatefulWidget {
  final SportsVenue? initialVenue;

  const AddEditGroundPage({super.key, this.initialVenue});

  @override
  ConsumerState<AddEditGroundPage> createState() => _AddEditGroundPageState();
}

class _AddEditGroundPageState extends ConsumerState<AddEditGroundPage> {
  int _currentStep = 0;
  final int _totalSteps = 4;

  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _postalCodeController;
  late TextEditingController _countryController;
  late TextEditingController _pricePerHourController;
  late TextEditingController _weekendPriceController;
  late TextEditingController _peakHourPriceController;
  late TextEditingController _contactPhoneController;
  late TextEditingController _contactEmailController;
  late TextEditingController _openingTimeController;
  late TextEditingController _closingTimeController;
  late TextEditingController _imageUrlController;

  final MapController _mapController = MapController();
  final ImagePicker _picker = ImagePicker();

  String _groundType = 'BOX_CRICKET';
  String _selectedEnvironment = 'OUTDOOR';
  String _selectedState = 'Rajasthan';
  String? _selectedCity = 'Jaipur';
  List<String> _availableDistricts = [];

  double _latitude = 26.9124;
  double _longitude = 75.7873;

  final List<({String id, String label, String icon, String primarySport})> _allGroundTypes = const [
    (id: 'LEATHER_PITCH_GROUND', label: 'Leather Cricket Ground', icon: '🏏', primarySport: 'Cricket'),
    (id: 'TENNIS_CRICKET_GROUND', label: 'Tennis Cricket Ground', icon: '🎾', primarySport: 'Cricket'),
    (id: 'BOX_CRICKET', label: 'Box Cricket Turf', icon: '🥅', primarySport: 'Cricket'),
    (id: 'KABADDI_GROUND', label: 'Kabaddi Ground', icon: '🤼', primarySport: 'Kabaddi'),
    (id: 'KHO_KHO_GROUND', label: 'Kho-Kho Ground', icon: '🏃', primarySport: 'Kho-Kho'),
    (id: 'TENNIS_COURT', label: 'Tennis Court', icon: '🎾', primarySport: 'Tennis'),
    (id: 'FOOTBALL_TURF', label: 'Football Turf', icon: '⚽', primarySport: 'Football'),
    (id: 'BADMINTON_COURT', label: 'Badminton Court', icon: '🏸', primarySport: 'Badminton'),
    (id: 'BASKETBALL_COURT', label: 'Basketball Court', icon: '🏀', primarySport: 'Basketball'),
    (id: 'PICKLEBALL_COURT', label: 'Pickleball Court', icon: '🏓', primarySport: 'Pickleball'),
    (id: 'VOLLEYBALL_COURT', label: 'Volleyball Court', icon: '🏐', primarySport: 'Volleyball'),
    (id: 'SWIMMING_POOL', label: 'Swimming Pool', icon: '🏊', primarySport: 'Swimming'),
    (id: 'TABLE_TENNIS_HALL', label: 'Table Tennis Court', icon: '🏓', primarySport: 'Table Tennis'),
    (id: 'SQUASH_COURT', label: 'Squash Court', icon: '🧱', primarySport: 'Squash'),
    (id: 'HOCKEY_TURF', label: 'Hockey Ground', icon: '🏑', primarySport: 'Hockey'),
    (id: 'ATHLETICS_TRACK', label: 'Athletics Track', icon: '🏃', primarySport: 'Athletics'),
    (id: 'MULTI_SPORT_ARENA', label: 'Multi-Sport Arena', icon: '🏟️', primarySport: 'Multi-Sport'),
  ];

  final List<({String name, IconData icon})> _availableFacilities = const [
    (name: 'Floodlights', icon: Icons.lightbulb_outline),
    (name: 'Parking Area', icon: Icons.local_parking),
    (name: 'Changing Room & Showers', icon: Icons.meeting_room_outlined),
    (name: 'Washroom Facilities', icon: Icons.wc),
    (name: 'Drinking Water (RO)', icon: Icons.water_drop_outlined),
    (name: 'Turf / Artificial Grass', icon: Icons.grass),
    (name: 'AC Waiting Lounge', icon: Icons.ac_unit),
    (name: 'Equipment Rental', icon: Icons.sports_cricket_outlined),
    (name: 'First Aid Kit', icon: Icons.medical_services_outlined),
    (name: 'Cafeteria & Snacks', icon: Icons.fastfood_outlined),
    (name: 'CCTV Surveillance', icon: Icons.videocam_outlined),
    (name: 'Spectator Seating Gallery', icon: Icons.chair_alt_outlined),
  ];

  final Set<String> _selectedFacilities = {
    'Floodlights',
    'Parking Area',
    'Changing Room & Showers',
    'Drinking Water (RO)',
  };

  final List<String> _allDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  final Set<String> _selectedDays = {'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'};

  final List<String> _images = [];
  bool _isSubmitting = false;
  bool _isFetchingLocation = false;
  bool _customPricingEnabled = false;

  @override
  void initState() {
    super.initState();
    final v = widget.initialVenue;

    _nameController = TextEditingController(text: v?.name ?? '');
    _descriptionController = TextEditingController(text: v?.description ?? '');
    _addressController = TextEditingController(text: v?.address ?? '');
    _cityController = TextEditingController(text: v?.city ?? 'Jaipur');
    _stateController = TextEditingController(text: v?.state ?? 'Rajasthan');
    _postalCodeController = TextEditingController(text: '302001');
    _countryController = TextEditingController(text: 'India');
    _pricePerHourController = TextEditingController(
      text: v != null ? (v.startingPriceInPaise / 100).toStringAsFixed(0) : '800',
    );
    _weekendPriceController = TextEditingController(
      text: (v != null && v.weekendPriceInPaise != null) ? (v.weekendPriceInPaise! / 100).toStringAsFixed(0) : '1000',
    );
    _peakHourPriceController = TextEditingController(
      text: (v != null && v.peakHourPriceInPaise != null) ? (v.peakHourPriceInPaise! / 100).toStringAsFixed(0) : '1200',
    );
    _contactPhoneController = TextEditingController(text: v?.contactPhone ?? '');
    _contactEmailController = TextEditingController(text: v?.contactEmail ?? '');
    _openingTimeController = TextEditingController(text: v?.operatingHours.openingTime ?? '06:00');
    _closingTimeController = TextEditingController(text: v?.operatingHours.closingTime ?? '23:00');
    _imageUrlController = TextEditingController();

    if (v != null) {
      final fType = v.facilityType.toUpperCase();
      if (fType.contains('LEATHER') || fType.contains('STADIUM')) {
        _groundType = 'LEATHER_PITCH_GROUND';
      } else if (fType.contains('BOX')) {
        _groundType = 'BOX_CRICKET';
      } else if (fType.contains('TENNIS')) {
        _groundType = 'TENNIS_COURT';
      } else if (fType.contains('FOOTBALL')) {
        _groundType = 'FOOTBALL_TURF';
      } else if (fType.contains('BADMINTON')) {
        _groundType = 'BADMINTON_COURT';
      } else {
        _groundType = 'BOX_CRICKET';
      }
      _selectedEnvironment = v.indoorOutdoor.name.toUpperCase();
      _latitude = v.latitude;
      _longitude = v.longitude;
      _selectedFacilities.addAll(v.facilities);
      _images.addAll(v.gallery);
      _selectedState = v.state.isNotEmpty ? v.state : 'Rajasthan';
      _selectedCity = v.city.isNotEmpty ? v.city : 'Jaipur';
      if ((v.weekendPriceInPaise != null && v.weekendPriceInPaise != v.startingPriceInPaise) ||
          (v.peakHourPriceInPaise != null && v.peakHourPriceInPaise != v.startingPriceInPaise)) {
        _customPricingEnabled = true;
      }
    } else {
      _images.add('https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80');
    }

    _availableDistricts = IndiaLocationsData.getDistricts(_selectedState);
    if (!_availableDistricts.contains(_selectedCity) && _availableDistricts.isNotEmpty) {
      _selectedCity = _availableDistricts.first;
      _cityController.text = _selectedCity!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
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

  void _onStateSelected(String? newState) {
    if (newState == null || newState.isEmpty) return;
    setState(() {
      _selectedState = newState;
      _stateController.text = newState;
      _availableDistricts = IndiaLocationsData.getDistricts(newState);
      _selectedCity = _availableDistricts.isNotEmpty ? _availableDistricts.first : '';
      _cityController.text = _selectedCity ?? '';

      final coords = IndiaLocationsData.stateCoordinates[newState];
      if (coords != null) {
        _latitude = coords.lat;
        _longitude = coords.lng;
        _mapController.move(LatLng(coords.lat, coords.lng), 11.0);
      }
    });
  }

  void _onCitySelected(String? newCity) {
    if (newCity == null || newCity.isEmpty) return;
    setState(() {
      _selectedCity = newCity;
      _cityController.text = newCity;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isFetchingLocation = true);

    try {
      final locService = ref.read(locationServiceProvider);
      final loc = await locService.getCurrentLocation();

      if (mounted) {
        setState(() {
          final lat = loc.latitude ?? _latitude;
          final lng = loc.longitude ?? _longitude;
          _latitude = lat;
          _longitude = lng;

          if (loc.state.isNotEmpty) {
            final matchState = IndiaLocationsData.states.firstWhere(
              (s) => s.toLowerCase() == loc.state.toLowerCase(),
              orElse: () => _selectedState,
            );
            _selectedState = matchState;
            _stateController.text = matchState;
            _availableDistricts = IndiaLocationsData.getDistricts(matchState);
          }

          if (loc.city.isNotEmpty) {
            _selectedCity = loc.city;
            _cityController.text = loc.city;
          }

          _mapController.move(LatLng(lat, lng), 14.0);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('📍 GPS Location detected: {displayName}', {'displayName': '${loc.displayName}'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Could not fetch GPS: {toString}', {'toString': '${e.toString()}'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _images.add(file.path);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('📸 Photo added to ground gallery!')),
            backgroundColor: AppColors.primaryGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to pick photo: {toString}', {'toString': '${e.toString()}'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickMultipleImages() async {
    try {
      final List<XFile> files = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (files.isNotEmpty && mounted) {
        setState(() {
          _images.addAll(files.map((f) => f.path));
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('📸 Added {length} photo(s) to ground gallery!', {'length': '${files.length}'})),
            backgroundColor: AppColors.primaryGreen,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to pick photos: {toString}', {'toString': '${e.toString()}'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickTime(BuildContext context, TextEditingController controller) async {
    TimeOfDay initial = const TimeOfDay(hour: 6, minute: 0);
    final parts = controller.text.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1].split(' ')[0]);
      if (h != null && m != null) {
        initial = TimeOfDay(hour: h, minute: m);
      }
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      setState(() {
        controller.text = '$hour:$minute';
      });
    }
  }

  void _addManualImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://'))) {
      setState(() {
        _images.add(url);
        _imageUrlController.clear();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Please enter a valid HTTP/HTTPS image URL'))),
      );
    }
  }

  String _getPrimarySportForType(String typeId) {
    final match = _allGroundTypes.firstWhere(
      (t) => t.id == typeId,
      orElse: () => _allGroundTypes.first,
    );
    return match.primarySport;
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0) {
      return _step1Key.currentState?.validate() ?? false;
    }
    if (_currentStep == 1) {
      return _step2Key.currentState?.validate() ?? false;
    }
    if (_currentStep == 2) {
      return _step3Key.currentState?.validate() ?? false;
    }
    return true;
  }

  Future<void> _submitForm() async {
    if (!_validateCurrentStep()) return;

    setState(() => _isSubmitting = true);

    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      final primarySport = _getPrimarySportForType(_groundType);

      // Upload any local photos to backend first
      final List<String> finalImageUrls = [];
      for (final img in _images) {
        if (img.startsWith('http://') || img.startsWith('https://')) {
          finalImageUrls.add(img);
        } else {
          try {
            final uploaded = await remoteDS.uploadPhoto(img);
            if (uploaded.isNotEmpty) {
              finalImageUrls.add(uploaded);
            }
          } catch (e) {
            debugPrint('Error uploading photo $img: $e');
          }
        }
      }

      final List<String> computedImages = finalImageUrls.isNotEmpty
          ? finalImageUrls
          : (_images.isNotEmpty
              ? _images
              : ['https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?q=80&w=1000']);

      final currentUserId = ref.read(currentUserProvider)?.id ?? '';
      final payload = {
        'name': _nameController.text.trim(),
        if (currentUserId.isNotEmpty) 'ownerId': currentUserId,
        'groundType': _groundType,
        'description': _descriptionController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'country': _countryController.text.trim(),
        'address': _addressController.text.trim().replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), ''),
        'latitude': _latitude,
        'longitude': _longitude,
        'pricePerHour': double.tryParse(_pricePerHourController.text.trim()) ?? 800,
        'weekendPrice': double.tryParse(_weekendPriceController.text.trim()) ?? 1000,
        'peakHourPrice': double.tryParse(_peakHourPriceController.text.trim()) ?? 1200,
        'openingTime': _openingTimeController.text.trim(),
        'closingTime': _closingTimeController.text.trim(),
        'contactPhone': _contactPhoneController.text.trim(),
        'contactEmail': _contactEmailController.text.trim(),
        'sports': [primarySport],
        'facilities': [
          ..._selectedFacilities.where((f) => f != 'Outdoor' && f != 'Indoor' && f != 'Indoor & Outdoor'),
          _selectedEnvironment == 'INDOOR' ? 'Indoor' : (_selectedEnvironment == 'BOTH' ? 'Indoor & Outdoor' : 'Outdoor'),
        ],
        'availableDays': _selectedDays.toList(),
        'images': computedImages,
      };

      if (widget.initialVenue != null) {
        await remoteDS.updateGround(widget.initialVenue!.id, payload);
        ref.invalidate(venuesListProvider);
        ref.invalidate(myGroundsProvider);
        ref.read(myGroundsNotifierProvider.notifier).refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('✅ Ground details updated successfully!')),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        }
      } else {
        await ref.read(myGroundsNotifierProvider.notifier).registerGround(payload);
        ref.invalidate(venuesListProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('🎉 Ground submitted for Admin Verification! (PENDING_VERIFICATION 🟡)')),
              backgroundColor: AppColors.primary,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }

      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        final errStr = e.toString();
        final isAuthErr = errStr.contains('401') || errStr.toLowerCase().contains('unauthorized');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAuthErr
                  ? context.tr('Session expired. Please log in again to save your ground.')
                  : context.tr('Error saving ground: {errStr}', {'errStr': '$errStr'}),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
            action: isAuthErr
                ? SnackBarAction(
                    label: context.tr('LOG IN'),
                    textColor: Colors.yellowAccent,
                    onPressed: () => context.push(AppRoutes.login),
                  )
                : null,
          ),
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
    final authState = ref.watch(authNotifierProvider);
    final isAuthenticated = authState is Authenticated || authState is ProfileIncomplete;

    if (!isAuthenticated) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Register Ground / Venue')),
          backgroundColor: AppColors.lightSurface,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.login_rounded, size: 56, color: AppColors.primary),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('Login Required'),
                      style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('Please log in to your PlayXera account to register and list your sports ground or turf.'),
                      style: AppTypography.bodyMedium.copyWith(color: Colors.grey.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.push(AppRoutes.login),
                      icon: const Icon(Icons.login),
                      label: Text(context.tr('Log In to Continue')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(isEditing ? context.tr('Edit Ground Details') : context.tr('Register Ground / Turf')),
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStepperProgressHeader(),
            const Divider(height: 1, thickness: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: _buildCurrentStepContent(),
              ),
            ),
            _buildNavigationBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperProgressHeader() {
    final titles = ['Basic', 'Location', 'Pricing', 'Photos'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.lightSurface,
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      if (index < _currentStep || _validateCurrentStep()) {
                        setState(() => _currentStep = index);
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: isCompleted
                              ? AppColors.primaryGreen
                              : isCurrent
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                          child: isCompleted
                              ? const Icon(Icons.check, size: 14, color: Colors.white)
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isCurrent ? Colors.white : Colors.grey.shade700,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          titles[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                            color: isCurrent ? AppColors.primary : (isCompleted ? AppColors.textPrimary : Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index < _totalSteps - 1)
                  Container(
                    width: 14,
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    color: index < _currentStep ? AppColors.primaryGreen : Colors.grey.shade300,
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1BasicInfo();
      case 1:
        return _buildStep2LocationMap();
      case 2:
        return _buildStep3PricingHours();
      case 3:
        return _buildStep4FacilitiesPhotos();
      default:
        return const SizedBox();
    }
  }

  // STEP 1: All Games According to Ground Types (Supported Sports Removed)
  Widget _buildStep1BasicInfo() {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            icon: Icons.stadium_rounded,
            title: context.tr('Step 1: Ground Type & Info'),
            subtitle: context.tr('Select your game-specific ground type and enter venue details.'),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.tr('Ground / Arena Name *'),
              hintText: context.tr('e.g., Lords Turf & Box Cricket Arena'),
              prefixIcon: Icon(Icons.badge_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Enter ground name' : null,
          ),
          const SizedBox(height: 16),

          // Ground Type Dropdown matching all games
          Text(context.tr('Select Game / Ground Type *'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _groundType,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.sports_soccer_rounded),
              border: OutlineInputBorder(),
            ),
            isExpanded: true,
            items: _allGroundTypes.map((t) {
              return DropdownMenuItem(
                value: t.id,
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: SportImageResolver.buildSportImage(
                        slugOrName: t.primarySport,
                        size: 22,
                        fallback: Text(t.icon, style: const TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.label,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _groundType = val);
              }
            },
          ),
          const SizedBox(height: 16),

          // Ground Environment (Indoor / Outdoor)
          Text(context.tr('Ground Environment (Indoor / Outdoor) *'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.wb_sunny_outlined, size: 16),
                  label: Text(context.tr('Outdoor')),
                  selected: _selectedEnvironment == 'OUTDOOR',
                  onSelected: (val) {
                    if (val) setState(() => _selectedEnvironment = 'OUTDOOR');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.roofing_rounded, size: 16),
                  label: Text(context.tr('Indoor')),
                  selected: _selectedEnvironment == 'INDOOR',
                  onSelected: (val) {
                    if (val) setState(() => _selectedEnvironment = 'INDOOR');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.domain_rounded, size: 16),
                  label: Text(context.tr('Both')),
                  selected: _selectedEnvironment == 'BOTH',
                  onSelected: (val) {
                    if (val) setState(() => _selectedEnvironment = 'BOTH');
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.tr('Description & Features'),
              hintText: context.tr('Describe pitch quality, turf height, dimensions, net enclosure, lighting...'),
              prefixIcon: Icon(Icons.notes_rounded),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _contactPhoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.tr('Contact Phone *'),
                    hintText: '+91 98765 43210',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter phone' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _contactEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: context.tr('Email (Optional)'),
                    hintText: context.tr('arena@sports.com'),
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STEP 2: Automatic State & City Dropdown Selection + Smooth Interactive Map
  Widget _buildStep2LocationMap() {
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            icon: Icons.map_rounded,
            title: context.tr('Step 2: Location & Interactive Map'),
            subtitle: context.tr('Choose State & City automatically, or use GPS to set exact turf pin.'),
          ),
          const SizedBox(height: 14),

          // Current GPS Location Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _isFetchingLocation ? null : _useCurrentLocation,
              icon: _isFetchingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, color: AppColors.primary),
              label: Text(
                _isFetchingLocation ? context.tr('Detecting GPS Location...') : context.tr('Detect Exact Current Location (GPS)'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // State and City Auto-Choice Dropdowns
          Row(
            children: [
              // State Dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('State *'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      key: ValueKey('state_$_selectedState'),
                      value: _selectedState,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                      isExpanded: true,
                      items: IndiaLocationsData.states.map((st) {
                        return DropdownMenuItem(
                          value: st,
                          child: Text(st, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: _onStateSelected,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // City / District Dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('City / District *'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      key: ValueKey('city_${_selectedState}_$_selectedCity'),
                      value: _availableDistricts.contains(_selectedCity) ? _selectedCity : (_availableDistricts.isNotEmpty ? _availableDistricts.first : null),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                      isExpanded: true,
                      items: _availableDistricts.map((ct) {
                        return DropdownMenuItem(
                          value: ct,
                          child: Text(ct, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: _onCitySelected,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Street Address / Landmark Autocomplete
          LocationAutocompleteField(
            controller: _addressController,
            labelText: context.tr('Street Address / Landmark *'),
            hintText: context.tr('e.g., Near City Stadium, Ring Road, SKIT'),
            prefixIcon: const Icon(Icons.home_work_outlined),
            userLat: _latitude,
            userLng: _longitude,
            validator: (val) => val == null || val.trim().isEmpty ? 'Enter street address' : null,
            onSuggestionSelected: (suggestion) {
              setState(() {
                _addressController.text = suggestion.address.isNotEmpty ? suggestion.address : suggestion.name;
                _latitude = suggestion.latitude;
                _longitude = suggestion.longitude;
                if (suggestion.state != null && suggestion.state!.isNotEmpty) {
                  _onStateSelected(suggestion.state);
                }
                if (suggestion.city != null && suggestion.city!.isNotEmpty) {
                  _onCitySelected(suggestion.city);
                }
                _mapController.move(LatLng(_latitude, _longitude), 15.0);
              });
            },
          ),
          const SizedBox(height: 14),

          // Interactive Map Card
          Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  color: AppColors.surfaceContainerHigh,
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr('Tap or drag on map to position venue pin'),
                          style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 260,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                    child: Stack(
                      children: [
                        PlayxeraUnifiedMap(
                          controller: _mapController,
                          initialCenter: LatLng(_latitude, _longitude),
                          initialZoom: 14.0,
                          showControls: true,
                          showLayerToggle: true,
                          onTap: (point) {
                            setState(() {
                              _latitude = point.latitude;
                              _longitude = point.longitude;
                            });
                          },
                          markers: [
                            PlayxeraMapMarkers.locationPickerMarker(
                              position: LatLng(_latitude, _longitude),
                              coordinatesText: '${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)}',
                            ),
                          ],
                        ),
                        Positioned(
                          right: 12,
                          bottom: 68,
                          child: Material(
                            color: Colors.white,
                            elevation: 3,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: _isFetchingLocation ? null : _useCurrentLocation,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: _isFetchingLocation
                                    ? const Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(
                                        Icons.my_location_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 3: Pricing & Operating Hours
  Widget _buildStep3PricingHours() {
    return Form(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            icon: Icons.currency_rupee_rounded,
            title: context.tr('Step 3: Hourly Pricing & Timings'),
            subtitle: context.tr('Configure hourly rental rates and weekly opening/closing hours.'),
          ),
          const SizedBox(height: 16),

          // Primary Hourly Price
          TextFormField(
            controller: _pricePerHourController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              labelText: context.tr('Regular Price / Hour (₹) *'),
              hintText: '800',
              prefixIcon: const Icon(Icons.currency_rupee_rounded, color: AppColors.primary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              helperText: context.tr('Standard hourly rental rate for weekdays & regular hours'),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Enter hourly price' : null,
            onChanged: (val) {
              if (!_customPricingEnabled) {
                _weekendPriceController.text = val;
                _peakHourPriceController.text = val;
              }
            },
          ),
          const SizedBox(height: 14),

          // Custom Weekend & Peak Hours Pricing Toggle
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              color: AppColors.lightSurface,
            ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  title: Text(
                    context.tr('Custom Weekend & Peak Pricing'),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    _customPricingEnabled
                        ? context.tr('Separate rates for weekends and floodlit night hours')
                        : context.tr('Same regular rate applied for all times'),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  value: _customPricingEnabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() {
                      _customPricingEnabled = val;
                      if (!val) {
                        _weekendPriceController.text = _pricePerHourController.text;
                        _peakHourPriceController.text = _pricePerHourController.text;
                      }
                    });
                  },
                ),
                if (_customPricingEnabled) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _weekendPriceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: context.tr('Weekend Price / Hr'),
                              hintText: '1000',
                              prefixText: '₹ ',
                              prefixIcon: const Icon(Icons.weekend_rounded, size: 18),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _peakHourPriceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: context.tr('Peak / Night Lights'),
                              hintText: '1200',
                              prefixText: '₹ ',
                              prefixIcon: const Icon(Icons.nightlight_round, size: 18),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Operating Hours
          Text(context.tr('Operating Hours'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),

          // Quick timing presets
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: const Icon(Icons.bolt_rounded, size: 14, color: AppColors.primary),
                label: Text(context.tr('Standard (6 AM – 11 PM)'), style: TextStyle(fontSize: 11)),
                onPressed: () {
                  setState(() {
                    _openingTimeController.text = '06:00';
                    _closingTimeController.text = '23:00';
                  });
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.all_inclusive_rounded, size: 14, color: AppColors.primary),
                label: Text(context.tr('24 Hours Open'), style: TextStyle(fontSize: 11)),
                onPressed: () {
                  setState(() {
                    _openingTimeController.text = '00:00';
                    _closingTimeController.text = '23:59';
                  });
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.wb_sunny_outlined, size: 14, color: AppColors.primary),
                label: Text(context.tr('Daytime (6 AM – 7 PM)'), style: TextStyle(fontSize: 11)),
                onPressed: () {
                  setState(() {
                    _openingTimeController.text = '06:00';
                    _closingTimeController.text = '19:00';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(context, _openingTimeController),
                  child: IgnorePointer(
                    child: TextFormField(
                      controller: _openingTimeController,
                      decoration: InputDecoration(
                        labelText: context.tr('Opening Time'),
                        prefixIcon: const Icon(Icons.access_time_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(context, _closingTimeController),
                  child: IgnorePointer(
                    child: TextFormField(
                      controller: _closingTimeController,
                      decoration: InputDecoration(
                        labelText: context.tr('Closing Time'),
                        prefixIcon: const Icon(Icons.nightlight_round),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Operating Days
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Operating Days'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDays.clear();
                        _selectedDays.addAll(_allDays);
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(context.tr('All Days'), style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const Text(' • ', style: TextStyle(color: Colors.grey)),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDays.clear();
                        _selectedDays.addAll(['MON', 'TUE', 'WED', 'THU', 'FRI']);
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(context.tr('Mon-Fri'), style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const Text(' • ', style: TextStyle(color: Colors.grey)),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDays.clear();
                        _selectedDays.addAll(['SAT', 'SUN']);
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(context.tr('Sat-Sun'), style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allDays.map((day) {
              final isSel = _selectedDays.contains(day);
              return FilterChip(
                label: Text(day),
                selected: isSel,
                selectedColor: AppColors.primary,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSel ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedDays.add(day);
                    } else if (_selectedDays.length > 1) {
                      _selectedDays.remove(day);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // STEP 4: Facilities & Photo Upload (Camera / Gallery / Presets)
  Widget _buildStep4FacilitiesPhotos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.photo_library_rounded,
          title: context.tr('Step 4: Amenities & Photo Upload'),
          subtitle: context.tr('Upload the best photos of your ground and tick available amenities.'),
        ),
        const SizedBox(height: 16),

        // Photo Upload Options Card
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: AppColors.lightSurface,
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Upload Ground Photos'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Take photos with camera or select from your gallery.'),
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: Text(context.tr('Camera'), style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary.withAlpha(25),
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        onPressed: _pickMultipleImages,
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: Text(context.tr('Gallery'), style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Manual URL option
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _imageUrlController,
                        decoration: InputDecoration(
                          hintText: context.tr('Paste image link (https://...)'),
                          hintStyle: const TextStyle(fontSize: 12),
                          prefixIcon: const Icon(Icons.link, size: 18),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainerHigh,
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      onPressed: _addManualImageUrl,
                      child: Text(context.tr('Add Link')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Photo Gallery Preview
        if (_images.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Selected Photos ({length})', {'length': '${_images.length}'}),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                context.tr('First photo is Cover'),
                style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, idx) {
                if (idx == _images.length) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickMultipleImages,
                    child: Container(
                      width: 100,
                      height: 110,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey.shade100,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 28),
                          SizedBox(height: 4),
                          Text(ctx.tr('Add More'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  );
                }

                final img = _images[idx];
                final isLocal = !img.startsWith('http://') && !img.startsWith('https://');

                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 130,
                        height: 110,
                        color: Colors.grey.shade200,
                        child: isLocal
                            ? (kIsWeb
                                ? Image.network(img, fit: BoxFit.cover)
                                : Image.file(File(img), fit: BoxFit.cover))
                            : Image.network(
                                img,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                      ),
                    ),
                    if (idx == 0)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(180),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            ctx.tr('COVER'),
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    if (idx != 0)
                      Positioned(
                        bottom: 6,
                        left: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              final selected = _images.removeAt(idx);
                              _images.insert(0, selected);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ctx.tr('🌟 Photo set as Cover photo!')),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                ctx.tr('Set Cover'),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _images.removeAt(idx));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Facilities & Amenities Chips
        Text(context.tr('Facilities & Amenities'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _availableFacilities.map((f) {
            final isSelected = _selectedFacilities.contains(f.name);
            return FilterChip(
              avatar: Icon(
                f.icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
              label: Text(f.name),
              selected: isSelected,
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedFacilities.add(f.name);
                  } else {
                    _selectedFacilities.remove(f.name);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStepHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationBottomBar() {
    final isLastStep = _currentStep == _totalSteps - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _currentStep--);
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(context.tr('Back')),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastStep ? AppColors.primaryGreen : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _isSubmitting
                  ? null
                  : () {
                      if (_validateCurrentStep()) {
                        if (isLastStep) {
                          _submitForm();
                        } else {
                          setState(() => _currentStep++);
                        }
                      }
                    },
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      isLastStep
                          ? (widget.initialVenue != null ? 'Update Ground' : 'Register & Submit for Verification')
                          : context.tr('Continue to Step {currentStep}', {'currentStep': '${_currentStep + 2}'}),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

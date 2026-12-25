import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/data/india_locations_data.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/maps/playxera_unified_map.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../providers/business_owner_providers.dart';

class AddEditAcademyPage extends ConsumerStatefulWidget {
  final AcademyModel? academy;

  const AddEditAcademyPage({super.key, this.academy});

  @override
  ConsumerState<AddEditAcademyPage> createState() => _AddEditAcademyPageState();
}

class _AddEditAcademyPageState extends ConsumerState<AddEditAcademyPage> {
  static const List<String> allSports = [
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Swimming',
    'Kabaddi',
    'Kho-Kho',
    'Table Tennis',
    'Squash',
    'Hockey',
    'Chess',
    'Athletics',
    'Martial Arts',
    'Boxing',
    'Pickleball',
    'Padel',
    'Handball',
    'Rugby',
    'Archery',
    'Shooting',
    'Skating',
    'Cycling',
    'Golf',
    'Snooker',
    'Yoga',
    'Fitness',
    'Esports',
  ];

  static const List<String> allFacilities = [
    'Floodlights',
    'Changing Room',
    'Lockers',
    'Drinking Water',
    'Parking',
    'CCTV',
    'Certified Coaches',
    'Medical Room',
    'Pro Equipment',
    'Gym',
    'Washrooms',
    'Cafeteria',
    'First Aid',
    'Waiting Area',
  ];

  static const List<(String, String)> presetCoverImages = [
    (
      'Cricket Academy',
      'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Football Turf',
      'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Badminton Arena',
      'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Tennis Court',
      'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Multi-Sport Arena',
      'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
    ),
  ];

  int _currentStep = 0;
  bool _isSubmitting = false;
  bool _isLocating = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _playingAreaCtrl;
  late final TextEditingController _coachNameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _postalCodeCtrl;
  late final TextEditingController _monthlyFeeCtrl;
  late final TextEditingController _admissionFeeCtrl;
  late final TextEditingController _trialFeeCtrl;
  late final TextEditingController _openingTimeCtrl;
  late final TextEditingController _closingTimeCtrl;
  late final TextEditingController _imageUrlCtrl;

  String _selectedEnvironment = 'OUTDOOR';
  String _selectedState = 'Rajasthan';
  String? _selectedCity = 'Jaipur';
  List<String> _availableDistricts = [];
  double _latitude = 26.9124;
  double _longitude = 75.7873;

  final Set<String> _selectedSports = {};
  final Set<String> _selectedFacilities = {};
  final List<String> _images = [];
  final Set<String> _selectedDays = {
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  };

  bool get _isEdit => widget.academy != null;

  String _extractMeta(String desc, String key) {
    final m = RegExp('^$key:\\s*(.+)\$', multiLine: true, caseSensitive: false)
        .firstMatch(desc);
    return m?.group(1)?.trim() ?? '';
  }

  String _stripMetaLines(String desc) {
    final keys = [
      'Playing Area',
      'Head Coach',
      'Monthly Fee',
      'Admission Fee',
      'Trial Fee',
      'Environment',
      'Available Days',
      'Postal Code',
      'Opening Time',
      'Closing Time',
    ];
    return desc
        .split('\n')
        .where((line) {
          final trimmed = line.trim();
          return !keys.any(
            (k) => trimmed.toLowerCase().startsWith('${k.toLowerCase()}:'),
          );
        })
        .join('\n')
        .trim();
  }

  @override
  void initState() {
    super.initState();
    final a = widget.academy;
    final rawDesc = a?.description ?? '';

    _nameCtrl = TextEditingController(text: a?.name ?? '');
    _playingAreaCtrl =
        TextEditingController(text: _extractMeta(rawDesc, 'Playing Area'));
    _coachNameCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Head Coach').isNotEmpty
          ? _extractMeta(rawDesc, 'Head Coach')
          : ((a != null &&
                  a.coachNames.isNotEmpty &&
                  a.coachNames.first != 'Head Coach')
              ? a.coachNames.join(', ')
              : ''),
    );
    _descCtrl = TextEditingController(text: _stripMetaLines(rawDesc));
    _phoneCtrl = TextEditingController(text: a?.contactPhone ?? '');
    _emailCtrl = TextEditingController(text: a?.contactEmail ?? '');
    _addressCtrl = TextEditingController(text: a?.address ?? '');
    _postalCodeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Postal Code').isNotEmpty
          ? _extractMeta(rawDesc, 'Postal Code')
          : '302001',
    );
    _monthlyFeeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Monthly Fee').replaceAll(RegExp(r'[^\d.]'), '').isNotEmpty
          ? _extractMeta(rawDesc, 'Monthly Fee').replaceAll(RegExp(r'[^\d.]'), '')
          : '2000',
    );
    _admissionFeeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Admission Fee').replaceAll(RegExp(r'[^\d.]'), '').isNotEmpty
          ? _extractMeta(rawDesc, 'Admission Fee').replaceAll(RegExp(r'[^\d.]'), '')
          : '500',
    );
    _trialFeeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Trial Fee').replaceAll(RegExp(r'[^\d.]'), '').isNotEmpty
          ? _extractMeta(rawDesc, 'Trial Fee').replaceAll(RegExp(r'[^\d.]'), '')
          : '0',
    );
    _openingTimeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Opening Time').isNotEmpty
          ? _extractMeta(rawDesc, 'Opening Time')
          : '06:00',
    );
    _closingTimeCtrl = TextEditingController(
      text: _extractMeta(rawDesc, 'Closing Time').isNotEmpty
          ? _extractMeta(rawDesc, 'Closing Time')
          : '21:00',
    );
    _imageUrlCtrl = TextEditingController();

    final envMeta = _extractMeta(rawDesc, 'Environment').toUpperCase();
    if (envMeta == 'INDOOR' || envMeta == 'BOTH' || envMeta == 'OUTDOOR') {
      _selectedEnvironment = envMeta;
    }

    if (a != null) {
      if (a.state.isNotEmpty &&
          IndiaLocationsData.statesAndDistricts.containsKey(a.state)) {
        _selectedState = a.state;
      }
      _availableDistricts =
          IndiaLocationsData.statesAndDistricts[_selectedState] ?? ['Jaipur'];
      if (a.city.isNotEmpty) {
        if (!_availableDistricts.contains(a.city)) {
          _availableDistricts = [a.city, ..._availableDistricts];
        }
        _selectedCity = a.city;
      } else {
        _selectedCity = _availableDistricts.first;
      }
      if (a.latitude != 0 && a.longitude != 0) {
        _latitude = a.latitude;
        _longitude = a.longitude;
      }
      if (a.sports.isNotEmpty) {
        _selectedSports.addAll(a.sports);
      } else {
        _selectedSports.add('Cricket');
      }
      for (final f in a.facilities) {
        final name = (f['name'] ?? '').toString().trim();
        if (name == 'Indoor') {
          _selectedEnvironment = 'INDOOR';
        } else if (name == 'Indoor & Outdoor') {
          _selectedEnvironment = 'BOTH';
        } else if (name == 'Outdoor') {
          _selectedEnvironment = 'OUTDOOR';
        } else if (name.isNotEmpty) {
          _selectedFacilities.add(name);
        }
      }
      if (a.coverImage.isNotEmpty && !_images.contains(a.coverImage)) {
        _images.add(a.coverImage);
      }
      for (final img in a.gallery) {
        final s = img.toString();
        if (s.isNotEmpty && !_images.contains(s)) {
          _images.add(s);
        }
      }
    } else {
      _availableDistricts =
          IndiaLocationsData.statesAndDistricts[_selectedState] ?? ['Jaipur'];
      _selectedCity = _availableDistricts.first;
      _selectedSports.add('Cricket');
      _selectedFacilities
          .addAll(['Certified Coaches', 'Drinking Water', 'Parking']);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _playingAreaCtrl.dispose();
    _coachNameCtrl.dispose();
    _descCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _postalCodeCtrl.dispose();
    _monthlyFeeCtrl.dispose();
    _admissionFeeCtrl.dispose();
    _trialFeeCtrl.dispose();
    _openingTimeCtrl.dispose();
    _closingTimeCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      final loc = await AppLocationServiceImpl().getCurrentLocation();
      if (!mounted) return;
      if (loc.isMock || loc.latitude == null || loc.longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'Unable to fetch current location. Please enable GPS & allow permission.',
              ),
            ),
          ),
        );
        return;
      }
      setState(() {
        _latitude = loc.latitude!;
        _longitude = loc.longitude!;
        if (loc.address.isNotEmpty) {
          _addressCtrl.text = loc.address;
        }
        if (loc.state.isNotEmpty &&
            IndiaLocationsData.statesAndDistricts.containsKey(loc.state)) {
          _selectedState = loc.state;
          _availableDistricts =
              IndiaLocationsData.statesAndDistricts[_selectedState] ?? [];
        }
        if (loc.city.isNotEmpty) {
          if (!_availableDistricts.contains(loc.city)) {
            _availableDistricts = [loc.city, ..._availableDistricts];
          }
          _selectedCity = loc.city;
        }
      });
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final parts = ctrl.text.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '6') ?? 6,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      setState(() => ctrl.text = '$h:$m');
    }
  }

  Future<void> _uploadAndAddImage(XFile f) async {
    final ds = ref.read(academyRemoteDataSourceProvider);
    final uploadedUrl = await ds.uploadPhoto(f.path);
    if (uploadedUrl.trim().isNotEmpty && !_images.contains(uploadedUrl.trim())) {
      if (mounted) setState(() => _images.add(uploadedUrl.trim()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo upload failed. Please try again.')),
      );
    }
  }

  Future<void> _pickImages(ImageSource source) async {
    final picker = ImagePicker();
    try {
      if (source == ImageSource.gallery) {
        final files = await picker.pickMultiImage(maxWidth: 1200, imageQuality: 80);
        for (final f in files) {
          await _uploadAndAddImage(f);
        }
      } else {
        final f = await picker.pickImage(
          source: source,
          maxWidth: 1200,
          imageQuality: 80,
        );
        if (f != null) {
          await _uploadAndAddImage(f);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Photo upload failed: $e')),
      );
    }
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Academy Name is required'))),
        );
        return false;
      }
      if (_phoneCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Contact Phone is required'))),
        );
        return false;
      }
      if (_selectedSports.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Select at least one sport'))),
        );
        return false;
      }
    }
    if (_currentStep == 1 && _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Street Address is required'))),
      );
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_validateCurrentStep()) return;
    setState(() => _isSubmitting = true);

    final metaLines = <String>[
      if (_playingAreaCtrl.text.trim().isNotEmpty)
        'Playing Area: ${_playingAreaCtrl.text.trim()}',
      if (_coachNameCtrl.text.trim().isNotEmpty)
        'Head Coach: ${_coachNameCtrl.text.trim()}',
      'Environment: $_selectedEnvironment',
      'Monthly Fee: ₹${_monthlyFeeCtrl.text.trim().isEmpty ? '0' : _monthlyFeeCtrl.text.trim()}',
      'Admission Fee: ₹${_admissionFeeCtrl.text.trim().isEmpty ? '0' : _admissionFeeCtrl.text.trim()}',
      'Trial Fee: ₹${_trialFeeCtrl.text.trim().isEmpty ? '0' : _trialFeeCtrl.text.trim()}',
      'Available Days: ${_selectedDays.join(', ')}',
      if (_postalCodeCtrl.text.trim().isNotEmpty)
        'Postal Code: ${_postalCodeCtrl.text.trim()}',
      'Opening Time: ${_openingTimeCtrl.text.trim()}',
      'Closing Time: ${_closingTimeCtrl.text.trim()}',
    ];
    final bodyDesc = _descCtrl.text.trim();
    final fullDesc = bodyDesc.isEmpty
        ? metaLines.join('\n')
        : '$bodyDesc\n${metaLines.join('\n')}';

    final envLabel = _selectedEnvironment == 'INDOOR'
        ? 'Indoor'
        : (_selectedEnvironment == 'BOTH' ? 'Indoor & Outdoor' : 'Outdoor');

    final payload = <String, dynamic>{
      'academyName': _nameCtrl.text.trim(),
      'description': fullDesc,
      'phone': _phoneCtrl.text.trim(),
      if (_emailCtrl.text.trim().isNotEmpty) 'email': _emailCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'city': _selectedCity ?? 'Jaipur',
      'state': _selectedState,
      'country': 'India',
      'postalCode': _postalCodeCtrl.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
      'openingTime': _openingTimeCtrl.text.trim(),
      'closingTime': _closingTimeCtrl.text.trim(),
      'sports': _selectedSports.toList(),
      'facilities': [
        ..._selectedFacilities.where(
          (f) => f != 'Outdoor' && f != 'Indoor' && f != 'Indoor & Outdoor',
        ),
        envLabel,
      ],
      'images': _images,
      if (_images.isNotEmpty) 'coverImage': _images.first,
      if (_images.isNotEmpty) 'logoUrl': _images.first,
    };

    try {
      final ds = ref.read(academyRemoteDataSourceProvider);
      if (_isEdit) {
        await ds.updateAcademy(widget.academy!.id, payload);
      } else {
        await ds.createAcademy(payload);
      }
      ref.invalidate(myAcademiesProvider);
      await ref.read(myAcademiesNotifierProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? context.tr('Academy updated successfully!')
                : context.tr('Academy registered successfully!'),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed: {e}', {'e': '$e'}))),
        );
      }
    }
  }

  Widget _buildStepperHeader() {
    const labels = ['Basic', 'Location', 'Pricing', 'Photos'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == _currentStep;
          final done = i < _currentStep;
          return Expanded(
            child: InkWell(
              onTap: () {
                if (i <= _currentStep || _validateCurrentStep()) {
                  setState(() => _currentStep = i);
                }
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: done
                              ? AppColors.primaryGreen
                              : active
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                          child: done
                              ? const Icon(Icons.check,
                                  size: 14, color: Colors.white)
                              : Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        active ? Colors.white : Colors.black54,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr(labels[i]),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.bold : FontWeight.w500,
                            color: active
                                ? AppColors.primary
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < labels.length - 1)
                    Container(
                      width: 16,
                      height: 2,
                      color: done
                          ? AppColors.primaryGreen
                          : Colors.grey.shade300,
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEnvChip(String value, String label, IconData icon) {
    final selected = _selectedEnvironment == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => setState(() => _selectedEnvironment = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  context.tr(label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Basic() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepBanner(
          Icons.school_rounded,
          'Step 1: Academy Type & Info',
          'Select supported sports and enter complete academy details.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Academy Name *'),
            prefixIcon: const Icon(Icons.badge_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('Select Supported Sports *'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: allSports.map((sport) {
            final selected = _selectedSports.contains(sport);
            return FilterChip(
              label: Text(sport, style: const TextStyle(fontSize: 11.5)),
              selected: selected,
              selectedColor: AppColors.primary.withAlpha(35),
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _selectedSports.add(sport);
                  } else {
                    _selectedSports.remove(sport);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('Academy Environment (Indoor / Outdoor) *'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildEnvChip('OUTDOOR', 'Outdoor', Icons.wb_sunny_outlined),
            const SizedBox(width: 8),
            _buildEnvChip('INDOOR', 'Indoor', Icons.roofing_rounded),
            const SizedBox(width: 8),
            _buildEnvChip('BOTH', 'Both', Icons.apartment_rounded),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _playingAreaCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Playing Area / Dimensions'),
            hintText: 'e.g. 12,000 sq. ft. (100ft x 120ft)',
            prefixIcon: const Icon(Icons.aspect_ratio_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _coachNameCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Coach Name'),
            hintText: 'e.g. Rahul Sharma',
            prefixIcon: const Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _descCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.tr('Description & Coaching Features'),
            prefixIcon: const Icon(Icons.notes_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: context.tr('Contact Phone *'),
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: context.tr('Email (Optional)'),
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2Location() {
    final states = IndiaLocationsData.statesAndDistricts.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepBanner(
          Icons.map_rounded,
          'Step 2: Location & Interactive Map',
          'Choose State & City, or use GPS to set exact academy pin.',
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isLocating ? null : _useCurrentLocation,
            icon: _isLocating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
            label: Text(context.tr('Detect Exact Current Location (GPS)')),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: states.contains(_selectedState) ? _selectedState : states.first,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('State *'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: states
                    .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _selectedState = v;
                    _availableDistricts =
                        IndiaLocationsData.statesAndDistricts[v] ?? [];
                    _selectedCity = _availableDistricts.isNotEmpty
                        ? _availableDistricts.first
                        : null;
                  });
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: (_selectedCity != null &&
                        _availableDistricts.contains(_selectedCity))
                    ? _selectedCity
                    : (_availableDistricts.isNotEmpty
                        ? _availableDistricts.first
                        : null),
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('City / District *'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _availableDistricts
                    .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCity = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _addressCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Street Address / Landmark *'),
            prefixIcon: const Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _postalCodeCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('Postal / PIN Code'),
            prefixIcon: const Icon(Icons.markunread_mailbox_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 220,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                PlayxeraUnifiedMap(
                  initialCenter: LatLng(_latitude, _longitude),
                  initialZoom: 14,
                  markers: [
                    Marker(
                      point: LatLng(_latitude, _longitude),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 38,
                      ),
                    ),
                  ],
                  onRecenterUser: _useCurrentLocation,
                  onTap: (point) {
                    setState(() {
                      _latitude = point.latitude;
                      _longitude = point.longitude;
                    });
                  },
                ),
                Positioned(
                  right: 10,
                  bottom: 62,
                  child: FloatingActionButton.small(
                    heroTag: 'academy_gps_fab',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    onPressed: _isLocating ? null : _useCurrentLocation,
                    child: const Icon(Icons.my_location_rounded, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Pricing() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepBanner(
          Icons.payments_rounded,
          'Step 3: Pricing, Timings & Facilities',
          'Set coaching fees, admission charges, hours & amenities.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _monthlyFeeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr('Monthly Fee (₹) *'),
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _admissionFeeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr('Admission Fee (₹)'),
                  prefixIcon: const Icon(Icons.receipt_long_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _trialFeeCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('Trial Session Fee (₹)'),
            hintText: '0 for Free Trial',
            prefixIcon: const Icon(Icons.sports_handball_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _openingTimeCtrl,
                readOnly: true,
                onTap: () => _pickTime(_openingTimeCtrl),
                decoration: InputDecoration(
                  labelText: context.tr('Opening Time'),
                  prefixIcon: const Icon(Icons.schedule_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _closingTimeCtrl,
                readOnly: true,
                onTap: () => _pickTime(_closingTimeCtrl),
                decoration: InputDecoration(
                  labelText: context.tr('Closing Time'),
                  prefixIcon: const Icon(Icons.schedule_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('Operating Days'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: days.map((d) {
            final sel = _selectedDays.contains(d);
            return FilterChip(
              label: Text(d, style: const TextStyle(fontSize: 11.5)),
              selected: sel,
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _selectedDays.add(d);
                  } else if (_selectedDays.length > 1) {
                    _selectedDays.remove(d);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('Facilities & Amenities'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: allFacilities.map((f) {
            final sel = _selectedFacilities.contains(f);
            return FilterChip(
              label: Text(f, style: const TextStyle(fontSize: 11.5)),
              selected: sel,
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _selectedFacilities.add(f);
                  } else {
                    _selectedFacilities.remove(f);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep4Photos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepBanner(
          Icons.photo_library_rounded,
          'Step 4: Academy Photos & Gallery',
          '1st photo is your Cover Photo. Add multiple photos or presets.',
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImages(ImageSource.gallery),
                icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.tr('Add Gallery Photos')),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _pickImages(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: Text(context.tr('Camera')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _imageUrlCtrl,
                decoration: InputDecoration(
                  hintText: context.tr('Or enter image URL...'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                final u = _imageUrlCtrl.text.trim();
                if (u.isNotEmpty && !_images.contains(u)) {
                  setState(() {
                    _images.add(u);
                    _imageUrlCtrl.clear();
                  });
                }
              },
              child: Text(context.tr('Add URL')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: presetCoverImages
              .map(
                (p) => ActionChip(
                  avatar: const Icon(Icons.add_circle_outline, size: 15),
                  label: Text(p.$1, style: const TextStyle(fontSize: 11)),
                  onPressed: () {
                    if (!_images.contains(p.$2)) {
                      setState(() => _images.add(p.$2));
                    }
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        if (_images.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                context.tr('No photos added yet'),
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _images.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (_, idx) {
              final img = _images[idx];
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: img.startsWith('data:image')
                        ? Image.memory(
                            base64Decode(
                              img
                                  .substring(img.indexOf(',') + 1)
                                  .replaceAll(RegExp(r'\s+'), ''),
                            ),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image_outlined),
                          )
                        : Image.network(
                            ImageUrlHelper.normalize(img),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                  ),
                  if (idx == 0)
                    Positioned(
                      left: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'COVER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: InkWell(
                      onTap: () => setState(() => _images.removeAt(idx)),
                      child: const CircleAvatar(
                        radius: 11,
                        backgroundColor: Colors.red,
                        child: Icon(Icons.close, size: 13, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _stepBanner(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(title),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                context.tr(subtitle),
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final stepContent = switch (_currentStep) {
      0 => _buildStep1Basic(),
      1 => _buildStep2Location(),
      2 => _buildStep3Pricing(),
      _ => _buildStep4Photos(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit
              ? context.tr('Edit Academy Details')
              : context.tr('Register Academy'),
        ),
      ),
      body: Column(
        children: [
          _buildStepperHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: stepContent,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() => _currentStep--),
                        child: Text(context.tr('Back')),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              if (!_validateCurrentStep()) return;
                              if (_currentStep < 3) {
                                setState(() => _currentStep++);
                              } else {
                                _submit();
                              }
                            },
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _currentStep < 3
                                  ? context.tr(
                                      'Continue to Step ${_currentStep + 2}',
                                    )
                                  : (_isEdit
                                      ? context.tr('Save Academy Details')
                                      : context.tr('Register Academy')),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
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
    );
  }
}

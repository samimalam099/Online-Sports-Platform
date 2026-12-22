import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../organizer/domain/entities/sport_config.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_organizer.dart';
import '../providers/tournament_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../../../../core/constants/indian_cities.dart';

import '../../../../core/localization/app_localizations.dart';
class CreateTournamentPage extends ConsumerStatefulWidget {
  const CreateTournamentPage({super.key});

  @override
  ConsumerState<CreateTournamentPage> createState() =>
      _CreateTournamentPageState();
}

class _CreateTournamentPageState extends ConsumerState<CreateTournamentPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController(text: 'Jaipur');
  final _stateController = TextEditingController(text: 'Rajasthan');
  final _cityFocusNode = FocusNode();
  final _stateFocusNode = FocusNode();
  final _entryFeeController = TextEditingController(text: '1500');
  final _prizePoolController = TextEditingController();
  final _maxTeamsController = TextEditingController(text: '16');

  String _selectedSportId = 'cricket';
  String _selectedSportName = 'Cricket';
  TournamentLevel _selectedLevel = TournamentLevel.local;
  ParticipantType _selectedParticipantType = ParticipantType.team;
  CompetitionFormat _selectedTournamentType = CompetitionFormat.groupKnockout;
  bool _isSubmitting = false;
  final _imagePicker = ImagePicker();
  String? _uploadedImageUrl;
  File? _localSelectedImage;
  bool _isUploadingImage = false;

  late final List<Map<String, String>> _sports = SportConfigRegistry.allSports
      .map((s) => {'id': s.id, 'name': s.name})
      .toList();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _cityFocusNode.dispose();
    _stateFocusNode.dispose();
    _entryFeeController.dispose();
    _prizePoolController.dispose();
    _maxTeamsController.dispose();
    super.dispose();
  }

  Future<void> _pickTournamentImage(ImageSource source) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _localSelectedImage = File(file.path);
          _isUploadingImage = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('📸 Uploading tournament image to server...')),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 1),
          ),
        );

        final repo = ref.read(tournamentRepositoryProvider);
        final url = await repo.uploadTournamentImage(file.path);

        if (!mounted) return;
        setState(() {
          _uploadedImageUrl = url;
          _isUploadingImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('✅ Tournament image uploaded successfully!')),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Image upload failed: {e}', {'e': '$e'})), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _submitTournament() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(tournamentRepositoryProvider);
      final feeVal =
          (double.tryParse(_entryFeeController.text.trim()) ?? 1500).toInt();
      final orgAuth = ref.read(organizerAuthStateProvider);
      final currUser = ref.read(currentUserProvider);
      final orgId = (orgAuth.organizer?.id != null && orgAuth.organizer!.id.isNotEmpty)
          ? orgAuth.organizer!.id
          : (currUser?.id ?? '');
      final orgName = (orgAuth.organizer?.organizationName != null && orgAuth.organizer!.organizationName.isNotEmpty)
          ? orgAuth.organizer!.organizationName
          : (currUser?.name ?? 'Organizer Club');

      final newTournament = Tournament(
        id: 'tourn_${DateTime.now().millisecondsSinceEpoch}',
        organizerId: orgId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        sportId: _selectedSportId,
        sportName: _selectedSportName,
        level: _selectedLevel,
        format: _selectedTournamentType,
        participantType: _selectedParticipantType,
        location:
            '${_cityController.text.trim()}, ${_stateController.text.trim()}',
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: 'India',
        latitude: 26.8530,
        longitude: 75.7684,
        venueId: 'v_101',
        venueName: 'Central Sports Complex',
        startDate: '2026-09-01',
        endDate: '2026-09-05',
        registrationStart: '2026-08-01',
        registrationEnd: '2026-08-30',
        maxParticipants: int.tryParse(_maxTeamsController.text.trim()) ?? 16,
        currentRegisteredTeams: 0,
        entryFee: feeVal,
        entryFeeInPaise: feeVal * 100,
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage: (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty)
            ? _uploadedImageUrl!
            : SportImageResolver.getSportImageUrl(_selectedSportName),
        prizePoolText: _prizePoolController.text.trim(),
        rulesSummary: 'Standard official tournament rules apply.',
        organizer: TournamentOrganizer(
          id: orgId,
          name: orgName,
          logo: (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty)
              ? _uploadedImageUrl!
              : '🏆',
          description: context.tr('Official verified tournament organizer'),
          isVerified: true,
          rating: 4.8,
          tournamentsOrganized: 5,
        ),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repo.createTournament(newTournament);
      ref.invalidate(tournamentsListProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Tournament published successfully!')),
            backgroundColor: Colors.green),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Error: {e}', {'e': '$e'})), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Create Tournament'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.tr('Tournament Name *'),
                  hintText: context.tr('e.g. Jaipur District Cricket Trophy'),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _selectedSportId,
                decoration: InputDecoration(
                  labelText: context.tr('Sport *'),
                  border: OutlineInputBorder(),
                ),
                items: _sports.map((s) {
                  return DropdownMenuItem(
                    value: s['id'],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: SportImageResolver.buildSportImage(
                            slugOrName: s['id']!,
                            size: 22,
                            fallback:
                                const Icon(Icons.sports_rounded, size: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(s['name']!),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedSportId = val;
                      _selectedSportName =
                          _sports.firstWhere((s) => s['id'] == val)['name']!;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TournamentLevel>(
                isExpanded: true,
                value: _selectedLevel,
                decoration: InputDecoration(
                  labelText: context.tr('Tournament Level *'),
                  border: OutlineInputBorder(),
                ),
                items: TournamentLevel.values.map((lvl) {
                  return DropdownMenuItem(
                    value: lvl,
                    child: Text(lvl.label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedLevel = val);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ParticipantType>(
                isExpanded: true,
                value: _selectedParticipantType,
                decoration: InputDecoration(
                  labelText: context.tr('Participant Category *'),
                  border: OutlineInputBorder(),
                ),
                items: ParticipantType.values.map((pt) {
                  return DropdownMenuItem(
                    value: pt,
                    child: Text(pt.label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedParticipantType = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TournamentType>(
                isExpanded: true,
                value: _selectedTournamentType,
                decoration: InputDecoration(
                  labelText: context.tr('Match Format *'),
                  border: OutlineInputBorder(),
                ),
                items: TournamentType.values.map((tt) {
                  return DropdownMenuItem(
                    value: tt,
                    child: Text(tt.label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedTournamentType = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return RawAutocomplete<String>(
                          focusNode: _cityFocusNode,
                          textEditingController: _cityController,
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return kIndianCities;
                            }
                            return kIndianCities.where((String city) => city
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase()));
                          },
                          onSelected: (String selection) {
                            _cityController.text = selection;
                          },
                          fieldViewBuilder: (context, controller, focusNode,
                              onEditingComplete) {
                            return TextFormField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                labelText: context.tr('City'),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.location_city_outlined),
                              ),
                            );
                          },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: constraints.maxWidth,
                                  constraints:
                                      const BoxConstraints(maxHeight: 200),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (context, index) {
                                      final option = options.elementAt(index);
                                      return ListTile(
                                        dense: true,
                                        leading: const Icon(
                                            Icons.location_city_rounded,
                                            size: 16),
                                        title: Text(option,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600)),
                                        onTap: () => onSelected(option),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return RawAutocomplete<String>(
                          focusNode: _stateFocusNode,
                          textEditingController: _stateController,
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return kIndianStates;
                            }
                            return kIndianStates.where((String state) => state
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase()));
                          },
                          onSelected: (String selection) {
                            _stateController.text = selection;
                          },
                          fieldViewBuilder: (context, controller, focusNode,
                              onEditingComplete) {
                            return TextFormField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                labelText: context.tr('State'),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.map_outlined),
                              ),
                            );
                          },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: constraints.maxWidth,
                                  constraints:
                                      const BoxConstraints(maxHeight: 200),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (context, index) {
                                      final option = options.elementAt(index);
                                      return ListTile(
                                        dense: true,
                                        leading: const Icon(Icons.map_rounded,
                                            size: 16),
                                        title: Text(option,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600)),
                                        onTap: () => onSelected(option),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _entryFeeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.tr('Entry Fee (₹)'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maxTeamsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.tr('Max Participants'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prizePoolController,
                decoration: InputDecoration(
                  labelText: context.tr('Prize Pool & Trophies'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.tr('Description & Tournament Rules'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // Front Image Upload Section
              Card(
                elevation: 0,
                color: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.image, size: 20, color: Colors.indigo),
                              SizedBox(width: 8),
                              Text(
                                context.tr('Tournament Front Image / Banner'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          if (_uploadedImageUrl != null || _localSelectedImage != null)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              onPressed: () {
                                setState(() {
                                  _uploadedImageUrl = null;
                                  _localSelectedImage = null;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_localSelectedImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb
                              ? Image.network(
                                  _localSelectedImage!.path,
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  _localSelectedImage!,
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        const SizedBox(height: 8),
                      ] else if (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            ImageUrlHelper.normalize(_uploadedImageUrl!),
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (_isUploadingImage)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              SizedBox(width: 8),
                              Text(context.tr('Uploading image...'), style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickTournamentImage(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library, size: 18),
                                label: Text(_uploadedImageUrl != null ? context.tr('Change Image') : context.tr('Pick from Gallery')),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => _pickTournamentImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt, size: 18),
                              label: Text(context.tr('Camera')),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitTournament,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(context.tr('Publish Tournament'),
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

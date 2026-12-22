import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/location_autocomplete_field.dart';
import '../../domain/entities/organizer_event.dart';
import '../../domain/entities/sport_config.dart';
import '../providers/organizer_auth_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../tournaments/domain/entities/tournament.dart';
import '../../../tournaments/domain/entities/tournament_enums.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../tournaments/domain/entities/tournament_organizer.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../../core/constants/indian_cities.dart';

import '../../../../core/localization/app_localizations.dart';
class CreateEventStepperPage extends ConsumerStatefulWidget {
  const CreateEventStepperPage({super.key});

  @override
  ConsumerState<CreateEventStepperPage> createState() =>
      _CreateEventStepperPageState();
}

class _CreateEventStepperPageState
    extends ConsumerState<CreateEventStepperPage> {
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>();
  final _customGameFormKey = GlobalKey<FormState>();

  // Step 1: Basic Information Controllers
  final _eventNameController = TextEditingController();
  final _eventDescController = TextEditingController();
  final _prizePoolController = TextEditingController();
  final _bannerUrlController = TextEditingController();
  File? _selectedImageFile;
  bool _isUploadingImage = false;
  final ImagePicker _imagePicker = ImagePicker();
  final _contactInfoController = TextEditingController();
  final _venueController = TextEditingController();
  double _venueLatitude = 26.9124;
  double _venueLongitude = 75.7873;
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');
  final _cityFocusNode = FocusNode();
  final _stateFocusNode = FocusNode();

  DateTime _startDate = DateTime.now().add(const Duration(days: 14));
  DateTime _endDate = DateTime.now().add(const Duration(days: 21));
  DateTime _registrationStart = DateTime.now();
  DateTime _registrationEnd = DateTime.now().add(const Duration(days: 10));

  // Step 2: Selected Sport
  SportConfig _selectedSport =
      SportConfigRegistry.allSports.first; // Cricket default

  // Step 3: Format & Custom Game
  late SportFormatConfig _selectedFormat;
  final _customGameNameController = TextEditingController();
  final _customGameDescController = TextEditingController();
  final _customPlayersCountController = TextEditingController(text: '2');
  final _customDurationController = TextEditingController(text: '30 mins');
  final _customScoringController = TextEditingController(text: 'Points System');
  final _customMatchFormatController =
      TextEditingController(text: 'Best of 3 Sets');
  final _customSubsRulesController =
      TextEditingController(text: 'Rolling Substitutions');
  final _customRulesTextController = TextEditingController();
  bool _customIsTeamBased = true;

  // Step 4: Tournament Configuration & Registration Settings
  String _tournamentType = 'Group Stage + Knockout';
  final List<String> _tournamentTypes = [
    'Group Stage + Knockout',
    'Knockout',
    'League',
    'Round Robin',
    'Double Elimination',
    'Friendly Match',
    'Custom',
  ];

  final _maxTeamsController = TextEditingController(text: '16');
  final _minTeamsController = TextEditingController(text: '8');
  final _playersPerTeamController = TextEditingController(text: '11');
  final _maxSquadSizeController = TextEditingController(text: '15');
  final _substitutesController = TextEditingController(text: '4');
  final _maxPlayersController = TextEditingController(text: '128');

  bool _isFreeEvent = false;
  final _registrationFeeController = TextEditingController(text: '1500');
  bool _isApprovalRequired = true;

  // Step 5: Rules & Regulations
  List<String> _rules = [];
  final _newRuleController = TextEditingController();

  // Step 6: Status
  String _eventStatus = 'Registration Open';

  @override
  void initState() {
    super.initState();
    _selectedFormat = _selectedSport.formats.first;
    _rules = List.from(_selectedSport.defaultRules);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSportsFromBackend();
    });
  }

  Future<void> _syncSportsFromBackend() async {
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.get('/sports?limit=100');
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _eventNameController.dispose();
    _eventDescController.dispose();
    _prizePoolController.dispose();
    _bannerUrlController.dispose();
    _contactInfoController.dispose();
    _venueController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _cityFocusNode.dispose();
    _stateFocusNode.dispose();

    _customGameNameController.dispose();
    _customGameDescController.dispose();
    _customPlayersCountController.dispose();
    _customDurationController.dispose();
    _customScoringController.dispose();
    _customMatchFormatController.dispose();
    _customSubsRulesController.dispose();
    _customRulesTextController.dispose();

    _maxTeamsController.dispose();
    _minTeamsController.dispose();
    _playersPerTeamController.dispose();
    _maxSquadSizeController.dispose();
    _substitutesController.dispose();
    _maxPlayersController.dispose();
    _registrationFeeController.dispose();
    _newRuleController.dispose();
    super.dispose();
  }

  void _onSportChanged(SportConfig sport) {
    setState(() {
      _selectedSport = sport;
      _selectedFormat = sport.formats.first;
      _rules = List.from(sport.defaultRules);
      if (sport.id == 'cricket') {
        _playersPerTeamController.text = '11';
        _maxSquadSizeController.text = '15';
      } else if (sport.id == 'football') {
        _playersPerTeamController.text = '11';
        _maxSquadSizeController.text = '18';
      } else if (sport.id == 'basketball') {
        _playersPerTeamController.text = '5';
        _maxSquadSizeController.text = '12';
      } else if (!sport.isTeamSport) {
        _playersPerTeamController.text = '1';
        _maxSquadSizeController.text = '1';
      }
    });
  }

  void _onFormatChanged(SportFormatConfig format) {
    setState(() {
      _selectedFormat = format;
      if (format.defaultPlayersPerTeam > 0) {
        _playersPerTeamController.text = '${format.defaultPlayersPerTeam}';
      }
    });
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
          _selectedImageFile = File(file.path);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('📸 Tournament front image selected! Uploading to server...')),
            backgroundColor: AppColors.primaryGreen,
            duration: Duration(seconds: 2),
          ),
        );

        // Upload directly to backend
        setState(() => _isUploadingImage = true);
        try {
          final repo = ref.read(tournamentRepositoryProvider);
          final uploadedUrl = await repo.uploadTournamentImage(file.path);
          if (uploadedUrl.isNotEmpty && mounted) {
            setState(() {
              _bannerUrlController.text = uploadedUrl;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.tr('✅ Tournament banner uploaded successfully!')),
                backgroundColor: AppColors.primaryGreen,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } catch (err) {
          debugPrint('Image upload failed: $err');
        } finally {
          if (mounted) setState(() => _isUploadingImage = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to pick photo: {e}', {'e': '$e'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showImageSourcePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ctx.tr('Select Tournament Front Image'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), shape: BoxShape.circle),
                  child: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
                ),
                title: Text(ctx.tr('Choose from Gallery'), style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickTournamentImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryGreen.withAlpha(25), shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt_rounded, color: AppColors.primaryGreen),
                ),
                title: Text(ctx.tr('Take a Photo with Camera'), style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickTournamentImage(ImageSource.camera);
                },
              ),
              if (_selectedImageFile != null || _bannerUrlController.text.isNotEmpty)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.red.withAlpha(25), shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  ),
                  title: Text(ctx.tr('Remove Image'), style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _selectedImageFile = null;
                      _bannerUrlController.clear();
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, DateTime initialDate,
      ValueChanged<DateTime> onSelected) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _saveEvent({required bool isDraft}) async {
    final authState = ref.read(organizerAuthStateProvider);
    final currentUser = ref.read(currentUserProvider);
    final organizerId = (authState.organizer?.id != null && authState.organizer!.id.isNotEmpty)
        ? authState.organizer!.id
        : (currentUser?.id ?? '');

    final customConfig = _selectedSport.id == 'custom_game'
        ? CustomGameConfig(
            gameName: _customGameNameController.text.trim(),
            gameDescription: _customGameDescController.text.trim(),
            numberOfPlayers:
                int.tryParse(_customPlayersCountController.text) ?? 2,
            isTeamBased: _customIsTeamBased,
            matchDuration: _customDurationController.text.trim(),
            scoringSystem: _customScoringController.text.trim(),
            matchFormat: _customMatchFormatController.text.trim(),
            substitutionRules: _customSubsRulesController.text.trim(),
            customRules: _customRulesTextController.text.trim(),
          )
        : null;

    final event = OrganizerEvent(
      id: 'event_${DateTime.now().millisecondsSinceEpoch}',
      organizerId: organizerId,
      name: _eventNameController.text.trim().isEmpty
          ? 'New Tournament Event'
          : _eventNameController.text.trim(),
      description: _eventDescController.text.trim(),
      bannerUrl: _bannerUrlController.text.trim().isEmpty
          ? 'assets/images/playxera_logo.png'
          : _bannerUrlController.text.trim(),
      organizationName:
          authState.organizer?.organizationName ?? 'PlayXera Sports',
      contactInfo: _contactInfoController.text.trim(),
      sportId: _selectedSport.id,
      formatId: _selectedFormat.id,
      tournamentType: _tournamentType,
      venue: _venueController.text.trim().isEmpty
          ? 'Jaipur Sports Arena'
          : _venueController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      country: _countryController.text.trim().isEmpty
          ? 'India'
          : _countryController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      registrationStart: _registrationStart,
      registrationEnd: _registrationEnd,
      registrationFee: _isFreeEvent
          ? 0.0
          : (double.tryParse(_registrationFeeController.text) ?? 0.0),
      isPaid: !_isFreeEvent,
      isApprovalRequired: _isApprovalRequired,
      maxTeams: int.tryParse(_maxTeamsController.text) ?? 16,
      minTeams: int.tryParse(_minTeamsController.text) ?? 4,
      playersPerTeam: int.tryParse(_playersPerTeamController.text) ?? 1,
      maxSquadSize: int.tryParse(_maxSquadSizeController.text) ?? 15,
      substitutes: int.tryParse(_substitutesController.text) ?? 4,
      maxPlayers: int.tryParse(_maxPlayersController.text) ?? 128,
      status: isDraft ? 'Draft' : _eventStatus,
      rules: _rules,
      customGameConfig: customConfig,
      createdAt: DateTime.now(),
    );

    final feeInt =
        _isFreeEvent ? 0 : (int.tryParse(_registrationFeeController.text) ?? 0);
    final tournamentToCreate = Tournament(
      id: '',
      organizerId: organizerId,
      name: event.name,
      description: event.description,
      sportId: _selectedSport.id,
      sportName: _selectedSport.name,
      level: TournamentLevel.district,
      format: CompetitionFormat.league,
      location: _venueController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      country: _countryController.text.trim().isEmpty
          ? 'India'
          : _countryController.text.trim(),
      latitude: _venueLatitude,
      longitude: _venueLongitude,
      venueId: '',
      venueName: _venueController.text.trim(),
      startDate: _startDate.toIso8601String(),
      endDate: _endDate.toIso8601String(),
      registrationStart: _registrationStart.toIso8601String(),
      registrationEnd: _registrationEnd.toIso8601String(),
      maxParticipants: event.maxTeams,
      currentRegisteredTeams: 0,
      entryFee: feeInt,
      entryFeeInPaise: feeInt * 100,
      status:
          isDraft ? TournamentStatus.draft : TournamentStatus.registrationOpen,
      verificationStatus: TournamentVerificationStatus.verified,
      coverImage: event.bannerUrl,
      prizePoolText: _prizePoolController.text.trim(),
      rulesSummary: _rules.join('\n'),
      organizer: TournamentOrganizer(
        id: organizerId,
        name: event.organizationName,
        logo: event.bannerUrl,
        description: event.contactInfo,
      ),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await ref
          .read(tournamentRepositoryProvider)
          .createTournament(tournamentToCreate);
      ref.invalidate(organizerDashboardDataProvider);
      ref.invalidate(tournamentsListProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDraft
                ? context.tr('Event draft saved successfully!')
                : context.tr('Tournament "{name}" published successfully!', {'name': '${event.name}'}),
          ),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      context.go(AppRoutes.organizerDashboard);
    } catch (e) {
      debugPrint('Error syncing tournament to backend API: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to publish tournament: {e}', {'e': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: context.tr('Back to Organizer Dashboard'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go(AppRoutes.organizerDashboard);
            }
          },
        ),
        title: Text(context.tr('Create Tournament / Event')),
        actions: [
          TextButton.icon(
            onPressed: () => _saveEvent(isDraft: true),
            icon: const Icon(Icons.save_as_outlined, size: 16),
            label: Text(context.tr('Save Draft')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stepper(
        type: MediaQuery.of(context).size.width > 720
            ? StepperType.horizontal
            : StepperType.vertical,
        currentStep: _currentStep,
        onStepTapped: (step) {
          setState(() {
            _currentStep = step;
          });
        },
        onStepContinue: () {
          if (_currentStep == 0) {
            if (!_formKey1.currentState!.validate()) return;
          }
          if (_currentStep < 5) {
            setState(() {
              _currentStep += 1;
            });
          } else {
            _showPublishConfirmationDialog(context);
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() {
              _currentStep -= 1;
            });
          } else {
            context.pop();
          }
        },
        steps: [
          // Step 1: Basic Information
          Step(
            title: Text(context.tr('Basic Info')),
            isActive: _currentStep >= 0,
            content: _buildStep1BasicInfo(isDark),
          ),

          // Step 2: Select Sport/Game
          Step(
            title: Text(context.tr('Sport')),
            isActive: _currentStep >= 1,
            content: _buildStep2SelectSport(isDark),
          ),

          // Step 3: Format & Custom Game
          Step(
            title: Text(context.tr('Format')),
            isActive: _currentStep >= 2,
            content: _buildStep3FormatAndCustom(isDark),
          ),

          // Step 4: Tournament & Registration Config
          Step(
            title: Text(context.tr('Settings')),
            isActive: _currentStep >= 3,
            content: _buildStep4TournamentSettings(isDark),
          ),

          // Step 5: Rules & Regulations
          Step(
            title: Text(context.tr('Rules')),
            isActive: _currentStep >= 4,
            content: _buildStep5Rules(isDark),
          ),

          // Step 6: Preview & Publish
          Step(
            title: Text(context.tr('Preview')),
            isActive: _currentStep >= 5,
            content: _buildStep6Preview(isDark),
          ),
        ],
      ),
    );
  }

  // STEP 1: Basic Info Form
  Widget _buildStep1BasicInfo(bool isDark) {
    return Form(
      key: _formKey1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Step 1: Event Basic Information'), style: AppTypography.h3),
          const SizedBox(height: 16),

          TextFormField(
            controller: _eventNameController,
            decoration: InputDecoration(
              labelText: context.tr('Event / Tournament Name *'),
              hintText: context.tr('e.g. Jaipur Cricket Premier League 2026'),
              prefixIcon: Icon(Icons.emoji_events_outlined),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter event name';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _prizePoolController,
            decoration: InputDecoration(
              labelText: context.tr('Prize Pool (Optional)'),
              hintText: context.tr('e.g. ₹10,000 Cash Prize'),
              prefixIcon: Icon(Icons.card_giftcard_outlined),
            ),
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _eventDescController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.tr('Event Description (Optional)'),
              hintText: context.tr('Describe tournament details, eligibility, etc.'),
              prefixIcon: const Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 14),

          LocationAutocompleteField(
            controller: _venueController,
            labelText: context.tr('Venue / Stadium Name *'),
            hintText: context.tr('Search venue on Google or type manually'),
            helperText: context.tr('Pick from Google/Playxera list, or type your own ground name'),
            allowCustomEntry: true,
            prefixIcon: const Icon(Icons.location_on_outlined),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter venue';
              }
              return null;
            },
            onSuggestionSelected: (suggestion) {
              setState(() {
                _venueController.text = suggestion.name;
                // Keep existing/default coordinates when organizer enters a manual ground name
                if (suggestion.type != 'CUSTOM') {
                  _venueLatitude = suggestion.latitude;
                  _venueLongitude = suggestion.longitude;
                  if (suggestion.city != null && suggestion.city!.isNotEmpty) {
                    _cityController.text = suggestion.city!;
                  }
                  if (suggestion.state != null && suggestion.state!.isNotEmpty) {
                    _stateController.text = suggestion.state!;
                  }
                }
              });
            },
          ),
          const SizedBox(height: 14),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // City / District Autocomplete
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
                      fieldViewBuilder:
                          (context, controller, focusNode, onEditingComplete) {
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            labelText: context.tr('City / District *'),
                            hintText: context.tr('e.g. Jaipur, Delhi, Mumbai'),
                            prefixIcon: Icon(Icons.location_city_outlined),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please select city / district';
                            }
                            return null;
                          },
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
                              constraints: const BoxConstraints(maxHeight: 200),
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
                                        size: 16,
                                        color: AppColors.primary),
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
              // State Autocomplete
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
                      fieldViewBuilder:
                          (context, controller, focusNode, onEditingComplete) {
                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            labelText: context.tr('State *'),
                            hintText: context.tr('e.g. Rajasthan, Maharashtra'),
                            prefixIcon: Icon(Icons.map_outlined),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please select state';
                            }
                            return null;
                          },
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
                              constraints: const BoxConstraints(maxHeight: 200),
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
                                        size: 16, color: AppColors.primary),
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
          const SizedBox(height: 14),

          // Registration Window Dates (NOW ON TOP)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _selectDate(context, _registrationStart, (d) {
                    setState(() => _registrationStart = d);
                  }),
                  icon: const Icon(Icons.timer_outlined, size: 16),
                  label: Text(
                      context.tr('Reg Start: {day}/{month}', {'day': '${_registrationStart.day}', 'month': '${_registrationStart.month}'})),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context, _registrationEnd, (d) {
                    setState(() => _registrationEnd = d);
                  }),
                  icon: const Icon(Icons.timer_off_outlined, size: 16),
                  label: Text(
                      context.tr('Reg End: {day}/{month}', {'day': '${_registrationEnd.day}', 'month': '${_registrationEnd.month}'})),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tournament Start & End Dates (NOW BELOW)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context, _startDate, (d) {
                    setState(() => _startDate = d);
                  }),
                  icon: const Icon(Icons.calendar_month_outlined, size: 16),
                  label: Text(
                      context.tr('Start: {day}/{month}/{year}', {'day': '${_startDate.day}', 'month': '${_startDate.month}', 'year': '${_startDate.year}'})),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context, _endDate, (d) {
                    setState(() => _endDate = d);
                  }),
                  icon: const Icon(Icons.event_available_outlined, size: 16),
                  label: Text(
                      context.tr('End: {day}/{month}/{year}', {'day': '${_endDate.day}', 'month': '${_endDate.month}', 'year': '${_endDate.year}'})),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STEP 2: Select Sport Grid
  Widget _buildStep2SelectSport(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Step 2: Select Sport / Game'), style: AppTypography.h3),
        const SizedBox(height: 6),
        Text(context.tr('Choose the primary sport or select Other / Custom Game.')),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 2,
            mainAxisExtent: 82,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: SportConfigRegistry.allSports.length,
          itemBuilder: (ctx, index) {
            final sport = SportConfigRegistry.allSports[index];
            final isSelected = _selectedSport.id == sport.id;

            return InkWell(
              onTap: () => _onSportChanged(sport),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withAlpha(isDark ? 50 : 20)
                      : (isDark ? AppColors.darkSurfaceVariant : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark ? Colors.white12 : Colors.grey[300]!),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withAlpha(25)
                            : (isDark
                                ? Colors.white.withAlpha(12)
                                : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SportImageResolver.buildSportImage(
                        slugOrName: sport.id,
                        size: 38,
                        fallback: Icon(
                          sport.icon,
                          color: isSelected ? AppColors.primary : Colors.grey,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            ctx.tr(sport.name),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.primary : null,
                            ),
                          ),
                          Text(
                            sport.isTeamSport ? ctx.tr('Team Sport') : ctx.tr('Individual'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // STEP 3: Format & Custom Game Configuration
  Widget _buildStep3FormatAndCustom(bool isDark) {
    final isCustomGame = _selectedSport.id == 'custom_game';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              child: SportImageResolver.buildSportImage(
                slugOrName: _selectedSport.id,
                size: 30,
                fallback: const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: Text(
                isCustomGame
                    ? context.tr('Step 3: Custom Game Configuration')
                    : context.tr('Step 3: Select {name} Format', {'name': '${_selectedSport.name}'}),
                style: AppTypography.h3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!isCustomGame) ...[
          Text(context.tr('Available Sport Formats:')),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _selectedSport.formats.map((fmt) {
              final isSelected = _selectedFormat.id == fmt.id;
              return ChoiceChip(
                label: Text(context.tr(fmt.name)),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                onSelected: (_) => _onFormatChanged(fmt),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedFormat.description,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // Custom Game Configuration Form
          Form(
            key: _customGameFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _customGameNameController,
                  decoration: InputDecoration(
                    labelText: context.tr('Custom Game Name *'),
                    hintText: context.tr('e.g. Dodgeball, Ultimate Frisbee, Carrom'),
                    prefixIcon: Icon(Icons.sports_esports_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customGameDescController,
                  decoration: InputDecoration(
                    labelText: context.tr('Game Description'),
                    hintText: context.tr('Brief description of custom game...'),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _customPlayersCountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.tr('Players per Side'),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _customDurationController,
                        decoration: InputDecoration(
                          labelText: context.tr('Match Duration'),
                          hintText: context.tr('e.g. 30 mins'),
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: Text(context.tr('Is Team-based Game?')),
                  value: _customIsTeamBased,
                  onChanged: (val) {
                    setState(() {
                      _customIsTeamBased = val;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customScoringController,
                  decoration: InputDecoration(
                    labelText: context.tr('Scoring System'),
                    hintText: context.tr('e.g. Points to 21, Goals, Round Wins'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // STEP 4: Tournament Settings & Registration
  Widget _buildStep4TournamentSettings(bool isDark) {
    final isTeamSport = _selectedSport.isTeamSport;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Step 4: Tournament & Registration Settings'),
            style: AppTypography.h3),
        const SizedBox(height: 16),

        // Tournament Format Dropdown
        DropdownButtonFormField<String>(
          isExpanded: true,
          value: _tournamentType,
          decoration: InputDecoration(
            labelText: context.tr('Tournament Structure / Type *'),
            prefixIcon: Icon(Icons.account_tree_outlined),
          ),
          items: _tournamentTypes.map((t) {
            return DropdownMenuItem(value: t, child: Text(t));
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _tournamentType = val);
          },
        ),
        const SizedBox(height: 14),

        // Dynamically show team vs individual limits
        if (isTeamSport) ...[
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _maxTeamsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Max Teams *'),
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _playersPerTeamController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Playing XI / Team Size'),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _maxSquadSizeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Max Squad Roster'),
                    prefixIcon: Icon(Icons.assignment_ind_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _substitutesController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Substitutes Allowed'),
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                ),
              ),
            ],
          ),
        ] else ...[
          TextFormField(
            controller: _maxPlayersController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.tr('Maximum Individual Participants *'),
              hintText: 'e.g. 64',
              prefixIcon: Icon(Icons.person_search_outlined),
            ),
          ),
        ],
        const SizedBox(height: 16),

        // Registration Fee Settings
        SwitchListTile(
          title: Text(context.tr('Free Registration Event?')),
          subtitle:
              Text(context.tr('No entry fee will be collected from participants.')),
          value: _isFreeEvent,
          onChanged: (val) {
            setState(() => _isFreeEvent = val);
          },
        ),
        if (!_isFreeEvent) ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: _registrationFeeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.tr('Registration Fee per Team/Player (₹) *'),
              prefixIcon: Icon(Icons.currency_rupee_rounded),
            ),
          ),
        ],
        const SizedBox(height: 12),

        SwitchListTile(
          title: Text(context.tr('Require Organizer Approval for Registration?')),
          subtitle:
              Text(context.tr('Review team roster details before accepting entry.')),
          value: _isApprovalRequired,
          onChanged: (val) {
            setState(() => _isApprovalRequired = val);
          },
        ),
      ],
    );
  }

  // STEP 5: Rules & Regulations Editor
  Widget _buildStep5Rules(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(context.tr('Step 5: Event Rules & Regulations'),
                  style: AppTypography.h3),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _rules = List.from(_selectedSport.defaultRules);
                });
              },
              icon: const Icon(Icons.restore_rounded, size: 16),
              label: Text(context.tr('Reset Defaults')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
            context.tr('Default rules loaded for {name} ({name2}). Customize as needed.', {'name': '${_selectedSport.name}', 'name2': '${_selectedFormat.name}'})),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newRuleController,
                decoration: InputDecoration(
                  hintText: context.tr('Add custom rule...'),
                  prefixIcon: Icon(Icons.add_task_rounded),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                if (_newRuleController.text.trim().isNotEmpty) {
                  setState(() {
                    _rules.add(_newRuleController.text.trim());
                    _newRuleController.clear();
                  });
                }
              },
              child: Text(context.tr('Add Rule')),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _rules.length,
          itemBuilder: (ctx, index) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
                title:
                    Text(_rules[index], style: const TextStyle(fontSize: 13)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red, size: 18),
                  onPressed: () {
                    setState(() {
                      _rules.removeAt(index);
                    });
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // STEP 6: Event Preview
  Widget _buildStep6Preview(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Step 6: Event Summary & Preview'), style: AppTypography.h3),
        // Tournament Front Image Card & Upload Button
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.image_outlined, color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          context.tr('Tournament Front Image / Poster'),
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    if (_isUploadingImage)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('Add a front cover banner, flyer, or poster for your tournament. Players will see this on the platform browse page.'),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                if (_selectedImageFile != null || _bannerUrlController.text.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        _selectedImageFile != null
                            ? (kIsWeb
                                ? Image.network(
                                    _selectedImageFile!.path,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    _selectedImageFile!,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ))
                            : Image.network(
                                _bannerUrlController.text.startsWith('http')
                                    ? _bannerUrlController.text
                                    : 'http://127.0.0.1:3000${_bannerUrlController.text}',
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 180,
                                  color: Colors.grey.shade200,
                                  child: const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
                                ),
                              ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedImageFile = null;
                                _bannerUrlController.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showImageSourcePicker(context),
                          icon: const Icon(Icons.change_circle_outlined, size: 18),
                          label: Text(context.tr('Change Image')),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  InkWell(
                    onTap: () => _showImageSourcePicker(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withAlpha(60),
                          width: 1.5,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(30),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_photo_alternate_rounded,
                                color: AppColors.primary, size: 28),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.tr('+ Add Tournament Front Image'),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr('Camera or Gallery (JPG, PNG, WebP)'),
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _eventNameController.text.isEmpty
                            ? context.tr('Jaipur Championship 2026')
                            : _eventNameController.text,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Chip(
                      label: Text(_eventStatus),
                      backgroundColor: AppColors.primaryGreen,
                      labelStyle:
                          const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
                if (_prizePoolController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _prizePoolController.text.trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.orangeAccent,
                    ),
                  ),
                ],
                const Divider(height: 24),
                Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Image.asset(
                        SportImageResolver.getSportAssetPath(_selectedSport.id),
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.sports_rounded,
                            color: AppColors.primary,
                            size: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selectedSport.name} (${_selectedFormat.name})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.account_tree_outlined,
                        color: Colors.purple, size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _tournamentType,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: Colors.red, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_venueController.text}, ${_cityController.text}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.currency_rupee_rounded,
                        color: Colors.teal, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _isFreeEvent
                            ? context.tr('FREE ENTRY')
                            : context.tr('₹{text} Registration Fee', {'text': '${_registrationFeeController.text}'}),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          isExpanded: true,
          value: _eventStatus,
          decoration: InputDecoration(
            labelText: context.tr('Publish Status *'),
            prefixIcon: Icon(Icons.publish_rounded),
          ),
          items: [
            DropdownMenuItem(
                value: 'Registration Open', child: Text(context.tr('Registration Open'))),
            DropdownMenuItem(value: 'Published', child: Text(context.tr('Published'))),
            DropdownMenuItem(value: 'Draft', child: Text(context.tr('Save as Draft'))),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _eventStatus = val);
          },
        ),
      ],
    );
  }

  void _showPublishConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Publish Event?')),
        content: Text(
            ctx.tr('Are you sure you want to publish "{text}" to PlayXera sports platform?', {'text': '${_eventNameController.text}'})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('Edit Details')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              _saveEvent(isDraft: false);
            },
            child: Text(ctx.tr('Publish Event'),
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

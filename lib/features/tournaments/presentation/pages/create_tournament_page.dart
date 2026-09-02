import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_organizer.dart';
import '../providers/tournament_providers.dart';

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
  final _entryFeeController = TextEditingController(text: '1500');
  final _prizePoolController =
      TextEditingController(text: '₹50,000 Cash Prize');
  final _maxTeamsController = TextEditingController(text: '16');

  String _selectedSportId = 'cricket';
  String _selectedSportName = 'Cricket';
  TournamentLevel _selectedLevel = TournamentLevel.local;
  ParticipantType _selectedParticipantType = ParticipantType.team;
  CompetitionFormat _selectedTournamentType = CompetitionFormat.groupKnockout;
  bool _isSubmitting = false;

  final List<Map<String, String>> _sports = [
    {'id': 'cricket', 'name': 'Cricket'},
    {'id': 'football', 'name': 'Football'},
    {'id': 'badminton', 'name': 'Badminton'},
    {'id': 'tennis', 'name': 'Tennis'},
    {'id': 'basketball', 'name': 'Basketball'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _entryFeeController.dispose();
    _prizePoolController.dispose();
    _maxTeamsController.dispose();
    super.dispose();
  }

  Future<void> _submitTournament() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(tournamentRepositoryProvider);
      final feeVal =
          (double.tryParse(_entryFeeController.text.trim()) ?? 1500).toInt();
      final newTournament = Tournament(
        id: 'tourn_${DateTime.now().millisecondsSinceEpoch}',
        organizerId: 'org_current',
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
        currentRegisteredTeams: 1,
        entryFee: feeVal,
        entryFeeInPaise: feeVal * 100,
        status: TournamentStatus.registrationOpen,
        verificationStatus: TournamentVerificationStatus.verified,
        coverImage:
            'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
        prizePoolText: _prizePoolController.text.trim(),
        rulesSummary: 'Standard official tournament rules apply.',
        organizer: const TournamentOrganizer(
          id: 'org_current',
          name: 'Organizer Club',
          logo: '🏆',
          description: 'Official verified tournament organizer',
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
        const SnackBar(
            content: Text('Tournament published successfully!'),
            backgroundColor: Colors.green),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Tournament')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tournament Name *',
                  hintText: 'e.g. Jaipur District Cricket Trophy',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedSportId,
                decoration: const InputDecoration(
                  labelText: 'Sport *',
                  border: OutlineInputBorder(),
                ),
                items: _sports.map((s) {
                  return DropdownMenuItem(
                    value: s['id'],
                    child: Text(s['name']!),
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
                value: _selectedLevel,
                decoration: const InputDecoration(
                  labelText: 'Tournament Level *',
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
                value: _selectedParticipantType,
                decoration: const InputDecoration(
                  labelText: 'Participant Category *',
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
                value: _selectedTournamentType,
                decoration: const InputDecoration(
                  labelText: 'Match Format *',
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
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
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
                      decoration: const InputDecoration(
                        labelText: 'Entry Fee (₹)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maxTeamsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Max Participants',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prizePoolController,
                decoration: const InputDecoration(
                  labelText: 'Prize Pool & Trophies',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description & Tournament Rules',
                  border: OutlineInputBorder(),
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
                      : const Text('Publish Tournament',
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

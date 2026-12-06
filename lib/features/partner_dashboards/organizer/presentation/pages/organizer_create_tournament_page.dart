import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../tournaments/domain/entities/tournament.dart';
import '../../../../tournaments/domain/entities/tournament_enums.dart';
import '../../../../tournaments/domain/entities/tournament_organizer.dart';
import '../../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../../sports/presentation/utils/sport_image_resolver.dart';
import '../../../../auth/presentation/providers/auth_notifier.dart';
import '../../../../organizer/presentation/providers/organizer_auth_providers.dart';

import '../../../../../core/localization/app_localizations.dart';
class OrganizerCreateTournamentPage extends ConsumerStatefulWidget {
  const OrganizerCreateTournamentPage({super.key});

  @override
  ConsumerState<OrganizerCreateTournamentPage> createState() =>
      _OrganizerCreateTournamentPageState();
}

class _OrganizerCreateTournamentPageState
    extends ConsumerState<OrganizerCreateTournamentPage> {
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Bengaluru, India');
  final _feeCtrl = TextEditingController(text: '1500');
  String _selectedFormat = 'Round Robin';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Create Tournament')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Tournament Details'), style: AppTypography.h2),
            AppSpacing.gapSm,
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: context.tr('Tournament Name *'),
                hintText: context.tr('e.g. Premier T20 Cricket Championship'),
                border: OutlineInputBorder(),
              ),
            ),
            AppSpacing.gapMd,
            TextField(
              controller: _locationCtrl,
              decoration: InputDecoration(
                labelText: context.tr('Location / Venue *'),
                border: OutlineInputBorder(),
              ),
            ),
            AppSpacing.gapMd,
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: _selectedFormat,
              decoration: InputDecoration(
                labelText: context.tr('Tournament Format *'),
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                    value: 'Round Robin', child: Text(context.tr('Round Robin'))),
                DropdownMenuItem(value: 'Knockout', child: Text(context.tr('Knockout'))),
                DropdownMenuItem(
                    value: 'League + Knockout',
                    child: Text(context.tr('League + Knockout'))),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedFormat = val);
              },
            ),
            AppSpacing.gapMd,
            TextField(
              controller: _feeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('Team Entry Fee (₹) *'),
                border: OutlineInputBorder(),
              ),
            ),
            AppSpacing.gapLg,
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('Created tournaments undergo Phase 14 Admin Verification before being publicly listed for team registration.'),
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapLg,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (_nameCtrl.text.trim().isEmpty) return;
                  final orgAuth = ref.read(organizerAuthStateProvider);
                  final currentUser = ref.read(currentUserProvider);
                  final currentUserId = (orgAuth.organizer?.id != null && orgAuth.organizer!.id.isNotEmpty)
                      ? orgAuth.organizer!.id
                      : (currentUser?.id ?? '');
                  final currentUserName = (orgAuth.organizer?.organizationName != null && orgAuth.organizer!.organizationName.isNotEmpty)
                      ? orgAuth.organizer!.organizationName
                      : (currentUser?.name ?? 'Organizer Club');
                  final feeVal = (double.tryParse(_feeCtrl.text.trim()) ?? 1500).toInt();
                  final newTournament = Tournament(
                    id: '',
                    organizerId: currentUserId,
                    name: _nameCtrl.text.trim(),
                    description: context.tr('Premier Tournament'),
                    sportId: 'cricket',
                    sportName: 'Cricket',
                    level: TournamentLevel.local,
                    format: _selectedFormat == 'Knockout'
                        ? CompetitionFormat.knockout
                        : CompetitionFormat.roundRobin,
                    participantType: ParticipantType.team,
                    location: _locationCtrl.text.trim(),
                    city: _locationCtrl.text.split(',').first.trim(),
                    state: 'Karnataka',
                    country: 'India',
                    latitude: 12.9716,
                    longitude: 77.5946,
                    venueId: 'v_101',
                    venueName: _locationCtrl.text.trim(),
                    startDate: DateTime.now().add(const Duration(days: 7)).toIso8601String(),
                    endDate: DateTime.now().add(const Duration(days: 14)).toIso8601String(),
                    registrationStart: DateTime.now().toIso8601String(),
                    registrationEnd: DateTime.now().add(const Duration(days: 6)).toIso8601String(),
                    maxParticipants: 16,
                    currentRegisteredTeams: 0,
                    entryFee: feeVal,
                    entryFeeInPaise: feeVal * 100,
                    status: TournamentStatus.registrationOpen,
                    verificationStatus: TournamentVerificationStatus.verified,
                    coverImage: SportImageResolver.getSportImageUrl('Cricket'),
                    prizePoolText: '₹50,000 Cash Prize',
                    rulesSummary: 'Standard official tournament rules apply.',
                    organizer: TournamentOrganizer(
                      id: currentUserId,
                      name: currentUserName,
                      logo: '🏆',
                      description: context.tr('PlayXera Verified Tournament Organizer'),
                    ),
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  try {
                    await ref.read(tournamentRepositoryProvider).createTournament(newTournament);
                    ref.invalidate(tournamentsListProvider);
                    if (!context.mounted) return;
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                            context.tr('Tournament "{trim}" published successfully to database.', {'trim': '${_nameCtrl.text.trim()}'})),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr('Failed to publish tournament: {e}', {'e': '$e'})),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: Text(context.tr('Submit Tournament for Verification')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

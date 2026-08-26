import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';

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
        title: const Text('Create Tournament'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tournament Details', style: AppTypography.h2),
            AppSpacing.gapSm,
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tournament Name *',
                hintText: 'e.g. Premier T20 Cricket Championship',
                border: OutlineInputBorder(),
              ),
            ),
            AppSpacing.gapMd,
            TextField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Location / Venue *',
                border: OutlineInputBorder(),
              ),
            ),
            AppSpacing.gapMd,
            DropdownButtonFormField<String>(
              value: _selectedFormat,
              decoration: const InputDecoration(
                labelText: 'Tournament Format *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                    value: 'Round Robin', child: Text('Round Robin')),
                DropdownMenuItem(value: 'Knockout', child: Text('Knockout')),
                DropdownMenuItem(
                    value: 'League + Knockout',
                    child: Text('League + Knockout')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedFormat = val);
              },
            ),
            AppSpacing.gapMd,
            TextField(
              controller: _feeCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Team Entry Fee (₹) *',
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
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Created tournaments undergo Phase 14 Admin Verification before being publicly listed for team registration.',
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
                onPressed: () {
                  if (_nameCtrl.text.trim().isEmpty) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Tournament "${_nameCtrl.text.trim()}" submitted for Admin Verification.'),
                    ),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Submit Tournament for Verification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

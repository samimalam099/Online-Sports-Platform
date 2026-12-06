import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/match_official_assignment.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class OfficialAssignmentPage extends ConsumerStatefulWidget {
  final String matchId;
  const OfficialAssignmentPage({super.key, required this.matchId});

  @override
  ConsumerState<OfficialAssignmentPage> createState() =>
      _OfficialAssignmentPageState();
}

class _OfficialAssignmentPageState
    extends ConsumerState<OfficialAssignmentPage> {
  final _nameController = TextEditingController();
  final _certController = TextEditingController();
  OfficialRole _selectedRole = OfficialRole.mainUmpire;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _certController.dispose();
    super.dispose();
  }

  Future<void> _assignOfficial() async {
    final name = _nameController.text.trim();
    final cert = _certController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(tournamentRepositoryProvider);
      await repo.assignMatchOfficial(
        MatchOfficialAssignment(
          id: 'moa_${DateTime.now().millisecondsSinceEpoch}',
          matchId: widget.matchId,
          officialId: 'off_${DateTime.now().millisecondsSinceEpoch}',
          officialName: name,
          officialAvatar: 'https://i.pravatar.cc/150?img=60',
          role: _selectedRole,
          certificationNumber: cert.isEmpty ? 'FED-OFFICIAL-2026' : cert,
          isConfirmed: true,
          assignedAt: DateTime.now(),
        ),
      );

      ref.invalidate(matchOfficialsProvider(widget.matchId));
      _nameController.clear();
      _certController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Match Official Assigned!')),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Error: {e}', {'e': '$e'})), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final officialsAsync = ref.watch(matchOfficialsProvider(widget.matchId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Assign Match Officials - {matchId}', {'matchId': '${widget.matchId}'}))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Add Official / Referees'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: context.tr('Official Name *'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<OfficialRole>(
              isExpanded: true,
              value: _selectedRole,
              decoration: InputDecoration(
                labelText: context.tr('Role *'),
                border: OutlineInputBorder(),
              ),
              items: OfficialRole.values.map((role) {
                return DropdownMenuItem(
                  value: role,
                  child: Text(role.label),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedRole = val);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _certController,
              decoration: InputDecoration(
                labelText: context.tr('Federation Certification ID'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _assignOfficial,
                icon: const Icon(Icons.person_add),
                label: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(context.tr('Assign Official')),
              ),
            ),
            const Divider(height: 32),
            Text(context.tr('Assigned Officials'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: officialsAsync.when(
                data: (officials) {
                  if (officials.isEmpty) {
                    return Center(
                        child: Text(context.tr('No officials assigned yet.')));
                  }
                  return ListView.builder(
                    itemCount: officials.length,
                    itemBuilder: (context, index) {
                      final o = officials[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(o.officialAvatar),
                        ),
                        title: Text(o.officialName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            context.tr('{label} • Cert: {certificationNumber}', {'label': '${o.role.label}', 'certificationNumber': '${o.certificationNumber}'})),
                        trailing:
                            const Icon(Icons.check_circle, color: Colors.green),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

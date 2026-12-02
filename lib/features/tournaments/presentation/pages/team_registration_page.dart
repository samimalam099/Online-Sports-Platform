import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
class TeamRegistrationPage extends ConsumerStatefulWidget {
  final String tournamentId;
  const TeamRegistrationPage({super.key, required this.tournamentId});

  @override
  ConsumerState<TeamRegistrationPage> createState() =>
      _TeamRegistrationPageState();
}

class _TeamRegistrationPageState extends ConsumerState<TeamRegistrationPage> {
  final _teamNameController = TextEditingController();
  final _captainNameController = TextEditingController(text: 'Rahul Sharma');
  bool _isSubmitting = false;

  @override
  void dispose() {
    _teamNameController.dispose();
    _captainNameController.dispose();
    super.dispose();
  }

  Future<void> _submitTeam() async {
    final teamName = _teamNameController.text.trim();
    if (teamName.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Team Registered! Proceeding to entry fee payment.')),
            backgroundColor: Colors.green),
      );
      context.push('/tournament/${widget.tournamentId}/register');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Register Team Squad'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Team Squad Details'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _teamNameController,
              decoration: InputDecoration(
                labelText: context.tr('Team Name *'),
                hintText: context.tr('e.g. Pink City Warriors'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _captainNameController,
              decoration: InputDecoration(
                labelText: context.tr('Captain Name *'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text(context.tr('Squad Roster (Min 11, Max 15 Players)'),
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('C')),
                title: Text(context.tr('Rahul Sharma (Captain)')),
                subtitle: Text(context.tr('Right-hand bat / Fast bowler')),
              ),
            ),
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(context.tr('WK'))),
                title: Text(context.tr('Aman Verma (Wicketkeeper)')),
                subtitle: Text(context.tr('Right-hand batsman')),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitTeam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(context.tr('Submit Squad & Pay Entry Fee'),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

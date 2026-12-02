import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/academy_management_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademySportsPage extends ConsumerWidget {
  final String academyId;

  const AcademySportsPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sportsAsync = ref.watch(academySportsProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Academy Sports')),
      ),
      body: sportsAsync.when(
        data: (sports) {
          if (sports.isEmpty) {
            return Center(
                child: Text(context.tr('No sports listed for this academy.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sports.length,
            itemBuilder: (context, index) {
              final s = sports[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.sports, color: Colors.blue),
                  title: Text(s.sportId.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Skill levels: ${s.skillLevels.join(", ")}'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}

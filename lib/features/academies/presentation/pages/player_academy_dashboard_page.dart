import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/booking_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerAcademyDashboardPage extends ConsumerWidget {
  const PlayerAcademyDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipsAsync = ref.watch(myMembershipsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Player Academy Dashboard'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          membershipsAsync.when(
            data: (memberships) {
              if (memberships.isEmpty) {
                return Card(
                  elevation: 0,
                  color: Colors.grey.shade100,
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.school_outlined, size: 36, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(context.tr('No Active Academy Membership'), style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text(context.tr('Enroll in an academy to view your active memberships and attendance.'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              }

              final mem = memberships.first;
              return Card(
                color: Colors.blue.shade50,
                child: ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber, size: 36),
                  title: Text(mem.academyName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text(context.tr('Active Member • {sportName} ({batchName})', {'sportName': '${mem.sportName}', 'batchName': '${mem.batchName}'})),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Card(
              color: Colors.red.shade50,
              child: ListTile(
                title: Text(context.tr('No Academy Membership Found')),
                subtitle: Text('$err'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.fact_check, color: Colors.green),
            title: Text(context.tr('My Attendance')),
            subtitle: Text(context.tr('Track session attendance percentage')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/my-attendance'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.sports_tennis, color: Colors.purple),
            title: Text(context.tr('Book Academy Facilities')),
            subtitle: Text(context.tr('Courts, nets, & practice areas')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final activeAcademyId =
                  membershipsAsync.valueOrNull?.firstOrNull?.academyId ?? '';
              if (activeAcademyId.isNotEmpty) {
                context.push('/academies/$activeAcademyId/facilities');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('Please join an academy first'))),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.fitness_center, color: Colors.orange),
            title: Text(context.tr('Training Sessions')),
            subtitle: Text(context.tr('View schedule & reserve seats')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final activeAcademyId =
                  membershipsAsync.valueOrNull?.firstOrNull?.academyId ?? '';
              if (activeAcademyId.isNotEmpty) {
                context.push('/academies/$activeAcademyId/training-sessions');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('Please join an academy first'))),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.campaign, color: Colors.amber),
            title: Text(context.tr('Academy Announcements')),
            subtitle: Text(context.tr('Stay updated on notices & trials')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final activeAcademyId =
                  membershipsAsync.valueOrNull?.firstOrNull?.academyId ?? '';
              if (activeAcademyId.isNotEmpty) {
                context.push('/academies/$activeAcademyId/announcements');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('Please join an academy first'))),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

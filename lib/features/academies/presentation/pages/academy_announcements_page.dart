import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/academy_system_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyAnnouncementsPage extends ConsumerWidget {
  final String academyId;

  const AcademyAnnouncementsPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync =
        ref.watch(academyAnnouncementsListProvider(academyId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Academy Announcements'))),
      body: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Text(context.tr('No announcements posted.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final a = list[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(a.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const Icon(Icons.campaign, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(a.content),
                      const SizedBox(height: 8),
                      Text(
                        'Posted on ${a.createdAt.toString().split(" ")[0]} by ${a.createdBy}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, s) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../academies/presentation/providers/academy_system_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachProfilePage extends ConsumerWidget {
  final String coachId;

  const CoachProfilePage({super.key, required this.coachId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availabilityAsync = ref.watch(coachAvailabilityListProvider(coachId));
    final reviewsAsync = ref.watch(coachReviewsListProvider(coachId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Coach Profile'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                    radius: 36, child: Icon(Icons.person, size: 40)),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(context.tr('Coach Suresh Kumar'),
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                        SizedBox(width: 6),
                        Icon(Icons.verified, color: Colors.blue, size: 18),
                      ],
                    ),
                    Text(context.tr('BWF Level 2 Certified Coach • 8 Yrs Exp')),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        SizedBox(width: 4),
                        Text(context.tr('4.9 (42 reviews)'),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(context.tr('Coaching Specializations'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(context.tr('Badminton'))),
                Chip(label: Text(context.tr('Footwork Technique'))),
                Chip(label: Text(context.tr('Smash Power'))),
                Chip(label: Text(context.tr('Match Strategy'))),
              ],
            ),
            const SizedBox(height: 20),
            Text(context.tr('Weekly Availability Slots'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            availabilityAsync.when(
              data: (list) => Column(
                children: list
                    .map((a) => ListTile(
                          dense: true,
                          leading:
                              const Icon(Icons.schedule, color: Colors.blue),
                          title: Text(
                              '${a.dayOfWeek}: ${a.startTime} - ${a.endTime}'),
                        ))
                    .toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, s) => Text(context.tr('Error: {err}', {'err': '$err'})),
            ),
            const SizedBox(height: 20),
            Text(context.tr('Verified Player Reviews'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            reviewsAsync.when(
              data: (reviews) {
                if (reviews.isEmpty) return Text(context.tr('No reviews yet.'));
                return Column(
                  children: reviews
                      .map((r) => ListTile(
                            leading: const Icon(Icons.account_circle),
                            title: Text('${r.userName} (${r.rating}★)'),
                            subtitle: Text(r.comment),
                          ))
                      .toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, s) => Text(context.tr('Error: {err}', {'err': '$err'})),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  context.push('/coaches/$coachId/book');
                },
                child: Text(context.tr('Book 1-on-1 Coaching Session')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

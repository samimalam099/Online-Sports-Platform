import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/academy_system_providers.dart';

class AcademyFacilitiesPage extends ConsumerWidget {
  final String academyId;

  const AcademyFacilitiesPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilitiesAsync = ref.watch(academyFacilitiesListProvider(academyId));

    return Scaffold(
      appBar: AppBar(title: const Text('Academy Facilities & Courts')),
      body: facilitiesAsync.when(
        data: (facilities) {
          if (facilities.isEmpty) {
            return const Center(child: Text('No academy facilities listed.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: facilities.length,
            itemBuilder: (context, index) {
              final f = facilities[index];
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
                          Text(f.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: f.isMembersOnly
                                  ? Colors.orange.shade100
                                  : Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              f.isMembersOnly
                                  ? 'MEMBERS ONLY'
                                  : 'PUBLIC ACCESS',
                              style: TextStyle(
                                color: f.isMembersOnly
                                    ? Colors.orange.shade900
                                    : Colors.blue.shade900,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(f.description),
                      Text(
                          'Capacity: ${f.capacity} persons • Rule: ${f.pricingRule}'),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            context.push('/facilities/${f.id}/book');
                          },
                          child: const Text('Book Facility Slot'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

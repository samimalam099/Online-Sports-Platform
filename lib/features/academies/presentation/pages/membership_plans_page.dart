import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/academy_system_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class MembershipPlansPage extends ConsumerWidget {
  final String academyId;

  const MembershipPlansPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(membershipPlansListProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Membership Plans')),
      ),
      body: plansAsync.when(
        data: (plans) {
          if (plans.isEmpty) {
            return Center(child: Text(context.tr('No membership plans available.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(plan.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                          Text('₹${plan.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                          context.tr('Duration: {duration} ({durationDays} days)', {'duration': '${plan.duration}', 'durationDays': '${plan.durationDays}'}),
                          style: const TextStyle(
                              color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(plan.description),
                      if (plan.benefits.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(context.tr('Plan Benefits:'),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        ...plan.benefits.map((b) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle,
                                      color: Colors.green, size: 16),
                                  const SizedBox(width: 6),
                                  Expanded(
                                      child: Text('${b.rules} (${b.type})')),
                                ],
                              ),
                            )),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            context.push(
                                '/academies/$academyId/join?planId=${plan.id}');
                          },
                          child: Text(context.tr('Select Plan & Join')),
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
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MembershipSuccessPage extends StatelessWidget {
  final String? membershipId;

  const MembershipSuccessPage({super.key, this.membershipId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membership Confirmed')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 16),
            const Text(
              'Academy Membership Active!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Membership ID: ${membershipId ?? "mem_101"}\nPayment verified via backend gateway.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.go('/my-memberships'),
              child: const Text('View My Memberships'),
            ),
            TextButton(
              onPressed: () => context.go('/academies'),
              child: const Text('Back to Academies'),
            ),
          ],
        ),
      ),
    );
  }
}

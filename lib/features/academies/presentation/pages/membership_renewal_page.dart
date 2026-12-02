import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/academy_system_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class MembershipRenewalPage extends ConsumerStatefulWidget {
  final String membershipId;

  const MembershipRenewalPage({super.key, required this.membershipId});

  @override
  ConsumerState<MembershipRenewalPage> createState() =>
      _MembershipRenewalPageState();
}

class _MembershipRenewalPageState extends ConsumerState<MembershipRenewalPage> {
  String _selectedPlanId = 'plan_101_monthly';
  bool _isLoading = false;

  Future<void> _handleRenewal() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(academyMembershipRepoProvider);
      final res = await repo.renewMembership(
        membershipId: widget.membershipId,
        planId: _selectedPlanId,
        paymentMethod: 'UPI',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.tr('Membership successfully renewed for 30 days!'))),
        );
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Error: {toString}', {'toString': '${e.toString()}'}))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Renew Membership'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Select Renewal Plan'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedPlanId,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                    value: 'plan_101_monthly',
                    child: Text(context.tr('Monthly Renewal (₹2,500 - 30 Days)'))),
                DropdownMenuItem(
                    value: 'plan_101_quarterly',
                    child: Text(context.tr('Quarterly Renewal (₹6,500 - 90 Days)'))),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedPlanId = val);
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRenewal,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(context.tr('Pay & Renew Now')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

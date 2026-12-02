import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ReturnRequestPage extends ConsumerStatefulWidget {
  final String orderId;
  final String orderItemId;
  final String userId;
  final int itemPriceInPaise;

  const ReturnRequestPage({
    super.key,
    required this.orderId,
    required this.orderItemId,
    required this.userId,
    required this.itemPriceInPaise,
  });

  @override
  ConsumerState<ReturnRequestPage> createState() => _ReturnRequestPageState();
}

class _ReturnRequestPageState extends ConsumerState<ReturnRequestPage> {
  final _reasonController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitReturn() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Please enter a reason for your return request.'))),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(returnRepositoryProvider);
      await repo.requestReturn(
        orderId: widget.orderId,
        orderItemId: widget.orderItemId,
        userId: widget.userId,
        reason: reason,
        refundAmountInPaise: widget.itemPriceInPaise,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.tr('Return request submitted successfully.'))),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to submit return: {e}', {'e': '$e'}))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Request Return')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Order ID: {orderId}', {'orderId': '${widget.orderId}'}),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        context.tr('Refund Amount: ₹{toStringAsFixed}', {'toStringAsFixed': '${(widget.itemPriceInPaise / 100).toStringAsFixed(2)}'}),
                        style: const TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Reason for Return'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    context.tr('e.g. Defective item, wrong size received, or damaged packaging.'),
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReturn,
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(context.tr('Submit Return Request')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class InvoiceDetailPage extends ConsumerWidget {
  const InvoiceDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(userInvoicesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Tax Invoice Receipt')),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr('Downloading Tax Invoice PDF...'))),
              );
            },
          ),
        ],
      ),
      body: invoicesAsync.when(
        data: (invoices) {
          if (invoices.isEmpty) {
            return Center(child: Text(context.tr('No invoice found.')));
          }

          final inv = invoices.first;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Card(
              child: Padding(
                padding: AppSpacing.insetAllLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('TAX INVOICE'),
                            style: AppTypography.heading2
                                .copyWith(color: AppColors.primary)),
                        Chip(
                            label: Text(inv.status.toUpperCase()),
                            backgroundColor: Colors.green.withAlpha(30)),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Text(context.tr('Invoice #: {invoiceNumber}', {'invoiceNumber': '${inv.invoiceNumber}'}),
                        style: AppTypography.subtitle2),
                    Text('Date: ${inv.issuedAt.toString().split(' ')[0]}',
                        style: AppTypography.caption),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Service Details:'), style: AppTypography.body1),
                        Text('${inv.referenceType} (${inv.referenceId})',
                            style: AppTypography.subtitle2),
                      ],
                    ),
                    AppSpacing.gapSm,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Base Amount:'), style: AppTypography.body1),
                        Text('₹${(inv.amount - inv.tax).toStringAsFixed(2)}',
                            style: AppTypography.body1),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('GST Tax (18%):'), style: AppTypography.caption),
                        Text('₹${inv.tax.toStringAsFixed(2)}',
                            style: AppTypography.caption),
                      ],
                    ),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Total Amount Paid:'),
                            style: AppTypography.heading3),
                        Text('₹${inv.amount.toStringAsFixed(2)}',
                            style: AppTypography.heading2
                                .copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading invoice: {err}', {'err': '$err'}))),
      ),
    );
  }
}

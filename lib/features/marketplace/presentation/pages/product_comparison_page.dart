import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ProductComparisonPage extends ConsumerWidget {
  const ProductComparisonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparisonAsync = ref.watch(productComparisonProvider);
    final comparisonProductIds = ref.watch(comparisonProductIdsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Product Comparison')),
        actions: [
          if (comparisonProductIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              tooltip: context.tr('Clear Comparison'),
              onPressed: () {
                ref.read(comparisonProductIdsProvider.notifier).state = [];
              },
            ),
        ],
      ),
      body: comparisonAsync.when(
        data: (comparison) {
          if (comparison == null || comparison.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.compare_arrows,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('Select 2 to 4 products to compare'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('{length} product(s) currently selected', {'length': '${comparisonProductIds.length}'}),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: DataTable(
                  columns: [
                    DataColumn(
                        label: Text(context.tr('Feature / Attribute'),
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    ...comparison.products.map(
                      (p) => DataColumn(
                        label: SizedBox(
                          width: 140,
                          child: Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                  rows: comparison.comparisonFields.map((field) {
                    return DataRow(
                      cells: [
                        DataCell(Text(field.label,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600))),
                        ...comparison.products.map((p) {
                          final val =
                              field.productValues[p.id] ?? 'Not specified';
                          return DataCell(
                            Text(
                              val,
                              style: TextStyle(
                                color: val == 'Not specified'
                                    ? Colors.grey
                                    : Colors.black87,
                                fontStyle: val == 'Not specified'
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text(context.tr('Error loading comparison: {err}', {'err': '$err'}))),
      ),
    );
  }
}

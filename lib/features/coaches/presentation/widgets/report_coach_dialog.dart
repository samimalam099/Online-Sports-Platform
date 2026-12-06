import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ReportCoachDialog extends ConsumerStatefulWidget {
  final String coachId;
  final String coachName;

  const ReportCoachDialog({
    super.key,
    required this.coachId,
    required this.coachName,
  });

  @override
  ConsumerState<ReportCoachDialog> createState() => _ReportCoachDialogState();
}

class _ReportCoachDialogState extends ConsumerState<ReportCoachDialog> {
  ReportCategory _selectedCategory = ReportCategory.incorrectInfo;
  final TextEditingController _descController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Report Profile: {coachName}', {'coachName': '${widget.coachName}'})),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Select a category for your report. Our moderation team will investigate confidentially.'),
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ReportCategory>(
              isExpanded: true,
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: context.tr('Reason for Report'),
                border: OutlineInputBorder(),
              ),
              items: ReportCategory.values.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat.label),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
                  });
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: context.tr('Additional Details'),
                hintText: context.tr('Describe the issue clearly...'),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        ElevatedButton(
          onPressed: _isSubmitting
              ? null
              : () async {
                  setState(() => _isSubmitting = true);
                  final repo = ref.read(coachRepositoryProvider);
                  await repo.reportCoach(
                    coachId: widget.coachId,
                    userId: 'current_user',
                    category: _selectedCategory,
                    description: _descController.text,
                  );
                  if (!mounted) return;
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                          context.tr('Report submitted successfully. Thank you for keeping our community safe.')),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.tr('Submit Report')),
        ),
      ],
    );
  }
}

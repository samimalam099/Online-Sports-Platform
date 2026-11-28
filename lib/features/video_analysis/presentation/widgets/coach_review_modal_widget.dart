import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../coaches/presentation/providers/coach_providers.dart';
import '../providers/video_analysis_providers.dart';

class CoachReviewModalWidget extends ConsumerStatefulWidget {
  final String sessionId;

  const CoachReviewModalWidget({super.key, required this.sessionId});

  @override
  ConsumerState<CoachReviewModalWidget> createState() =>
      _CoachReviewModalWidgetState();
}

class _CoachReviewModalWidgetState
    extends ConsumerState<CoachReviewModalWidget> {
  String? _selectedCoachId;
  String? _selectedCoachName;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coachesAsync = ref.watch(coachesListProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Request Coach Review', style: AppTypography.h2),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            'Share this video analysis report with a verified coach to receive professional feedback.',
            style: AppTypography.caption,
          ),
          AppSpacing.gapMd,
          coachesAsync.when(
            data: (coaches) {
              if (coaches.isEmpty) {
                return const Text('No coaches available for selection.');
              }
              return DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Select Coach',
                  border: OutlineInputBorder(),
                ),
                value: _selectedCoachId,
                items: coaches.map((c) {
                  return DropdownMenuItem<String>(
                    value: c.id,
                    child: Text('${c.name} (${c.sports.first.toUpperCase()})'),
                  );
                }).toList(),
                onChanged: (val) {
                  final coach = coaches.firstWhere((c) => c.id == val);
                  setState(() {
                    _selectedCoachId = val;
                    _selectedCoachName = coach.name;
                  });
                },
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const Text('Failed to load coaches.'),
          ),
          AppSpacing.gapMd,
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Message for Coach',
              hintText: 'Ask specific questions about your technique...',
              border: OutlineInputBorder(),
            ),
          ),
          AppSpacing.gapMd,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (_selectedCoachId == null || _isSubmitting)
                  ? null
                  : () async {
                      setState(() => _isSubmitting = true);
                      await ref
                          .read(videoAnalysisRepositoryProvider)
                          .requestCoachReview(
                            sessionId: widget.sessionId,
                            coachId: _selectedCoachId!,
                            coachName: _selectedCoachName ?? 'Coach',
                            comment: _commentController.text,
                          );
                      setState(() => _isSubmitting = false);
                      if (mounted) {
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Coach review request sent! Coach will be notified.',
                            ),
                          ),
                        );
                      }
                    },
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send Review Request'),
            ),
          ),
        ],
      ),
    );
  }
}

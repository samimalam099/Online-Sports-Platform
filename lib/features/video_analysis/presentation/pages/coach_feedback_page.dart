import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/coach_video_review.dart';
import '../providers/video_analysis_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachFeedbackPage extends ConsumerStatefulWidget {
  final String videoId;

  const CoachFeedbackPage({
    super.key,
    required this.videoId,
  });

  @override
  ConsumerState<CoachFeedbackPage> createState() => _CoachFeedbackPageState();
}

class _CoachFeedbackPageState extends ConsumerState<CoachFeedbackPage> {
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    final comments = _commentController.text.trim();
    if (comments.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(playerVideoRepositoryProvider);
      final currentUser = ref.read(currentUserProvider);
      final review = CoachVideoReview(
        id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
        videoId: widget.videoId,
        coachId: currentUser?.id ?? '',
        coachName: currentUser?.name ?? 'Coach',
        comments: comments,
        createdAt: DateTime.now(),
      );
      await repo.addCoachReview(review);
      ref.invalidate(coachReviewsProvider(widget.videoId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.tr('Coach feedback submitted successfully.'))),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Error: {e}', {'e': '$e'}))),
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
        title: Text(context.tr('Add Coach Feedback')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Technical Advice & Feedback'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    context.tr('Provide technical recommendations on biomechanics, stance, or follow-through...'),
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitFeedback,
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(context.tr('Submit Feedback')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

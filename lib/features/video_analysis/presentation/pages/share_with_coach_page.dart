import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/video_access.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ShareWithCoachPage extends ConsumerStatefulWidget {
  final String videoId;

  const ShareWithCoachPage({
    super.key,
    required this.videoId,
  });

  @override
  ConsumerState<ShareWithCoachPage> createState() => _ShareWithCoachPageState();
}

class _ShareWithCoachPageState extends ConsumerState<ShareWithCoachPage> {
  final _coachIdController = TextEditingController();
  bool _isSharing = false;

  @override
  void dispose() {
    _coachIdController.dispose();
    super.dispose();
  }

  Future<void> _shareVideo() async {
    final coachId = _coachIdController.text.trim();
    if (coachId.isEmpty) return;

    setState(() => _isSharing = true);

    try {
      final repo = ref.read(playerVideoRepositoryProvider);
      final access = VideoAccess(
        id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
        videoId: widget.videoId,
        userId: coachId,
        role: VideoAccessRole.coach,
      );
      await repo.grantAccess(access);
      await repo.updateVideoVisibility(
          widget.videoId, VideoVisibility.coachShared);

      ref.invalidate(playerVideoDetailProvider(widget.videoId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.tr('Access granted to coach {coachId} successfully.', {'coachId': '$coachId'}))),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to share video: {e}', {'e': '$e'}))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Share Video With Coach')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Select Certified Coach'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _coachIdController,
              decoration: InputDecoration(
                labelText: context.tr('Coach User ID or Handle'),
                hintText: context.tr('Enter Coach ID'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Granted permissions will allow the selected coach to view video playback and submit feedback notes.'),
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSharing ? null : _shareVideo,
                child: _isSharing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(context.tr('Grant Access & Share Video')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

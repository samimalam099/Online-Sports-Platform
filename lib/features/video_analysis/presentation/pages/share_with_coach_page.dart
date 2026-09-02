import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/video_access.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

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
  final _coachIdController = TextEditingController(text: 'coach_1');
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
              content: Text('Access granted to coach $coachId successfully.')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share video: $e')),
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
        title: const Text('Share Video With Coach'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Certified Coach',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _coachIdController,
              decoration: const InputDecoration(
                labelText: 'Coach User ID or Handle',
                hintText: 'e.g. coach_1',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Granted permissions will allow the selected coach to view video playback and submit feedback notes.',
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
                    : const Text('Grant Access & Share Video'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

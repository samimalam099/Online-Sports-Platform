import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

class VideoUploadPage extends ConsumerStatefulWidget {
  const VideoUploadPage({super.key});

  @override
  ConsumerState<VideoUploadPage> createState() => _VideoUploadPageState();
}

class _VideoUploadPageState extends ConsumerState<VideoUploadPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedSport = 'cricket';
  VideoVisibility _visibility = VideoVisibility.private;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _startUpload() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.video_library_outlined, color: Colors.orange),
            SizedBox(width: 8),
            Text('AI Video Analysis'),
          ],
        ),
        content: const Text(
          'Video Analysis Feature Status: NOT IMPLEMENTED.\n\n'
          'AI video processing and cloud storage (S3/GCS bucket) are currently not configured in the backend environment.\n\n'
          'Mock video uploads and fake AI analysis results have been disabled in accordance with production guidelines.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Performance Video'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.grey.shade400, style: BorderStyle.solid),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_upload_outlined,
                      size: 48, color: Colors.green),
                  const SizedBox(height: 8),
                  const Text('Select Practice Video File',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Supports MP4, MOV (Max 500 MB)',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Session Title',
                hintText: 'e.g. Off-side Cover Drive Practice',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description / Notes',
                hintText: 'Focus areas, coach instructions, etc.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedSport,
              decoration: const InputDecoration(
                labelText: 'Sport Type',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'cricket', child: Text('Cricket')),
                DropdownMenuItem(value: 'football', child: Text('Football')),
                DropdownMenuItem(value: 'tennis', child: Text('Tennis')),
                DropdownMenuItem(value: 'badminton', child: Text('Badminton')),
                DropdownMenuItem(
                    value: 'basketball', child: Text('Basketball')),
              ],
              onChanged: (val) =>
                  setState(() => _selectedSport = val ?? 'cricket'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<VideoVisibility>(
              value: _visibility,
              decoration: const InputDecoration(
                labelText: 'Default Privacy Level',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                    value: VideoVisibility.private,
                    child: Text('Private (Only Me)')),
                DropdownMenuItem(
                    value: VideoVisibility.coachShared,
                    child: Text('Share with Assigned Coach')),
              ],
              onChanged: (val) =>
                  setState(() => _visibility = val ?? VideoVisibility.private),
            ),
            const SizedBox(height: 24),
            if (_isUploading) ...[
              LinearProgressIndicator(value: _uploadProgress),
              const SizedBox(height: 8),
              Center(
                  child: Text(
                      '${(_uploadProgress * 100).toStringAsFixed(0)}% Uploaded')),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _startUpload,
                child: const Text('Start Resumable Upload'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

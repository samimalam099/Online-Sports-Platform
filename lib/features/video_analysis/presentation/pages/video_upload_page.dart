import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/video_analysis_enums.dart';

import '../../../../core/localization/app_localizations.dart';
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
  final bool _isUploading = false;
  final double _uploadProgress = 0.0;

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
          children: [
            Icon(Icons.video_library_outlined, color: Colors.orange),
            SizedBox(width: 8),
            Text(ctx.tr('AI Video Analysis')),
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
            child: Text(ctx.tr('OK')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Upload Performance Video')),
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
                  Text(context.tr('Select Practice Video File'),
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(context.tr('Supports MP4, MOV (Max 500 MB)'),
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: context.tr('Session Title'),
                hintText: context.tr('e.g. Off-side Cover Drive Practice'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('Description / Notes'),
                hintText: context.tr('Focus areas, coach instructions, etc.'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedSport,
              decoration: InputDecoration(
                labelText: context.tr('Sport Type'),
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'cricket', child: Text(context.tr('Cricket'))),
                DropdownMenuItem(value: 'football', child: Text(context.tr('Football'))),
                DropdownMenuItem(value: 'tennis', child: Text(context.tr('Tennis'))),
                DropdownMenuItem(value: 'badminton', child: Text(context.tr('Badminton'))),
                DropdownMenuItem(
                    value: 'basketball', child: Text(context.tr('Basketball'))),
              ],
              onChanged: (val) =>
                  setState(() => _selectedSport = val ?? 'cricket'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<VideoVisibility>(
              initialValue: _visibility,
              decoration: InputDecoration(
                labelText: context.tr('Default Privacy Level'),
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                    value: VideoVisibility.private,
                    child: Text(context.tr('Private (Only Me)'))),
                DropdownMenuItem(
                    value: VideoVisibility.coachShared,
                    child: Text(context.tr('Share with Assigned Coach'))),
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
                      context.tr('{toStringAsFixed}% Uploaded', {'toStringAsFixed': '${(_uploadProgress * 100).toStringAsFixed(0)}'}))),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _startUpload,
                child: Text(context.tr('Start Resumable Upload')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

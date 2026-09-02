import 'package:flutter/material.dart';

class VideoRecordPage extends StatefulWidget {
  const VideoRecordPage({super.key});

  @override
  State<VideoRecordPage> createState() => _VideoRecordPageState();
}

class _VideoRecordPageState extends State<VideoRecordPage> {
  bool _isRecording = false;
  int _recordedSeconds = 0;

  void _toggleRecord() {
    setState(() {
      _isRecording = !_isRecording;
    });
    if (!_isRecording) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Video recorded successfully! Ready to analyze.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Record Practice Session',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam,
                  size: 80,
                  color: _isRecording ? Colors.red : Colors.white54,
                ),
                const SizedBox(height: 16),
                Text(
                  _isRecording
                      ? 'RECORDING IN PROGRESS...'
                      : 'Align camera for side-view posture capture',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton.large(
                backgroundColor: _isRecording ? Colors.red : Colors.green,
                onPressed: _toggleRecord,
                child: Icon(
                    _isRecording ? Icons.stop : Icons.fiber_manual_record,
                    size: 40),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

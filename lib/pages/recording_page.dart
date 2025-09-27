import 'package:flutter/material.dart';
import 'package:medscribe/providers/recording_provider.dart';
import 'package:provider/provider.dart';

class RecordingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final recordingState = Provider.of<RecordingState>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Recording")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(recordingState.isRecording ? "Recording..." : "Stopped"),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (recordingState.isRecording) {
                  recordingState.stopRecording();
                } else {
                  recordingState.startRecording();
                }
              },
              child: Text(
                  recordingState.isRecording ? "Stop Recording" : "Start Recording"),
            ),
            if (recordingState.pendingChunks.isNotEmpty) ...[
              SizedBox(height: 20),
              Text("Pending Chunks: ${recordingState.pendingChunks.length}"),
            ]
          ],
        ),
      ),
    );
  }
}

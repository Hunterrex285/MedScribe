import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:hive/hive.dart';
import '../services/records_api.dart';
import '../services/upload_service.dart';

class RecordingState extends ChangeNotifier {
  final RecordsApi recordsApi;
  final UploadApi uploadApi;

  final String userId;
  final String patientId;
  final String patientName;
  final String templateId;

  RecordingState({
    required this.recordsApi,
    required this.uploadApi,
    required this.userId,
    required this.patientId,
    required this.patientName,
    required this.templateId,
  });

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _isRecording = false;
  bool get isRecording => _isRecording;

  String? _sessionId;
  int _chunkCounter = 0;
  Timer? _chunkTimer;
  late Box<String> _chunksBox;
  final List<String> _pendingChunks = [];
  bool _online = true;

  List<String> get pendingChunks => List.unmodifiable(_pendingChunks);
  bool get isOnline => _online;

  Future<void> init() async {
    await _recorder.openRecorder();
    _chunksBox = await Hive.openBox<String>('chunksBox');
    _pendingChunks
      ..clear()
      ..addAll(_chunksBox.values);
    notifyListeners();
  }

  void setOnline(bool online) {
    _online = online;
    if (_online) _retryPendingChunks();
    notifyListeners();
  }

  Future<void> startRecording() async {
    if (_isRecording) return;

    // 1. Create session
    _sessionId = await recordsApi.createSession(
      patientId: patientId,
      userId: userId,
      patientName: patientName,
      templateId: templateId,
    );
    _chunkCounter = 0;

    // 2. Start recorder
    await _recorder.startRecorder(
      toFile: 'temp_chunk.aac',
      codec: Codec.aacADTS,
    );

    // 3. Chunk timer
    _chunkTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_isRecording) _createAndUploadChunk();
    });

    _isRecording = true;
    notifyListeners();
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;
    await _recorder.stopRecorder();
    _isRecording = false;
    _chunkTimer?.cancel();
    notifyListeners();
  }

  Future<void> _createAndUploadChunk() async {
    final path = await _recorder.stopRecorder();
    if (path == null) return;

    final file = File(path);

    // restart recorder immediately
    await _recorder.startRecorder(
      toFile: 'temp_chunk.aac',
      codec: Codec.aacADTS,
    );

    _chunkCounter++;

    if (_online && _sessionId != null) {
      try {
        final presigned = await recordsApi.getPresignedUrl(
          sessionId: _sessionId!,
          chunkNumber: _chunkCounter,
          mimeType: "audio/aac",
        );

        await uploadApi.uploadAudioChunk(presigned['url'], file, mimeType: "audio/aac");

        await recordsApi.notifyChunkUploaded(
          sessionId: _sessionId!,
          gcsPath: presigned['gcsPath'],
          chunkNumber: _chunkCounter,
          isLast: false,
          totalChunks: _chunkCounter,
          publicUrl: presigned['publicUrl'],
          mimeType: "audio/aac",
          templateName: "New Patient Visit",
          templateId: templateId,
        );
      } catch (e) {
        await _saveChunkOffline(file);
      }
    } else {
      await _saveChunkOffline(file);
    }
  }

  Future<void> _saveChunkOffline(File file) async {
    await _chunksBox.add(file.path);
    _pendingChunks.add(file.path);
    notifyListeners();
  }

  Future<void> _retryPendingChunks() async {
    final keys = _chunksBox.keys.toList();
    for (var key in keys) {
      final path = _chunksBox.get(key);
      if (path == null) continue;

      try {
        await _uploadFileChunk(File(path));
        await _chunksBox.delete(key);
        _pendingChunks.remove(path);
      } catch (e) {
        debugPrint("Retry failed for $path: $e");
      }
    }
    notifyListeners();
  }

  Future<void> _uploadFileChunk(File file) async {
    if (_sessionId == null) return;
    _chunkCounter++;

    final presigned = await recordsApi.getPresignedUrl(
      sessionId: _sessionId!,
      chunkNumber: _chunkCounter,
      mimeType: "audio/aac",
    );

    await uploadApi.uploadAudioChunk(presigned['url'], file, mimeType: "audio/aac");

    await recordsApi.notifyChunkUploaded(
      sessionId: _sessionId!,
      gcsPath: presigned['gcsPath'],
      chunkNumber: _chunkCounter,
      isLast: false,
      totalChunks: _chunkCounter,
      publicUrl: presigned['publicUrl'],
      mimeType: "audio/aac",
      templateName: "New Patient Visit",
      templateId: templateId,
    );
  }

  @override
  void dispose() {
    _chunkTimer?.cancel();
    _recorder.closeRecorder();
    super.dispose();
  }
}

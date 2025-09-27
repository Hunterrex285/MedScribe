import 'package:dio/dio.dart';

class RecordsApi {
  final Dio _dio;

  RecordsApi(String baseUrl, String authToken)
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          headers: {"Authorization": "Bearer $authToken"},
        ));

  // Create a recording session
  Future<String> createSession({
    required String patientId,
    required String userId,
    required String patientName,
    required String templateId,
  }) async {
    final res = await _dio.post("/v1/upload-session", data: {
      "patientId": patientId,
      "userId": userId,
      "patientName": patientName,
      "status": "recording",
      "startTime": DateTime.now().toIso8601String(),
      "templateId": templateId,
    });
    return res.data['id'];
  }

  // Get presigned URL for chunk upload
  Future<Map<String, dynamic>> getPresignedUrl({
    required String sessionId,
    required int chunkNumber,
    String mimeType = "audio/wav",
  }) async {
    final res = await _dio.post("/v1/get-presigned-url", data: {
      "sessionId": sessionId,
      "chunkNumber": chunkNumber,
      "mimeType": mimeType,
    });
    return res.data;
  }

  // Notify backend that chunk is uploaded
  Future<void> notifyChunkUploaded({
    required String sessionId,
    required String gcsPath,
    required int chunkNumber,
    required bool isLast,
    required int totalChunks,
    required String publicUrl,
    required String mimeType,
    required String templateName,
    required String templateId,
    String model = "fast",
  }) async {
    await _dio.post("/v1/notify-chunk-uploaded", data: {
      "sessionId": sessionId,
      "gcsPath": gcsPath,
      "chunkNumber": chunkNumber,
      "isLast": isLast,
      "totalChunksClient": totalChunks,
      "publicUrl": publicUrl,
      "mimeType": mimeType,
      "selectedTemplate": templateName,
      "selectedTemplateId": templateId,
      "model": model,
    });
  }
}

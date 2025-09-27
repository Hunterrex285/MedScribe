import 'package:dio/dio.dart';
import 'dart:io';

class UploadApi {
  final Dio _dio = Dio();

  Future<Response> uploadAudioChunk(
    String presignedUrl,
    File audioFile, {
    String mimeType = "audio/wav",
  }) async {
    return await _dio.put(
      presignedUrl,
      data: audioFile.openRead(),
      options: Options(
        headers: {"Content-Type": mimeType},
      ),
    );
  }
}

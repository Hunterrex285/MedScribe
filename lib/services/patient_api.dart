import 'package:dio/dio.dart';

class PatientsApi {
  final Dio _dio;
  final String backendUrl;

  PatientsApi(String baseUrl, String authToken, {required this.backendUrl})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          headers: {"Authorization": "Bearer $authToken"},
        ));

  Future<List<Map<String, dynamic>>> getPatients(String userId) async {
    final res = await _dio.get("/v1/patients", queryParameters: {"userId": userId});
    return List<Map<String, dynamic>>.from(res.data['patients'] ?? []);
  }

  Future<String?> getPatientDbId(String email) async {
    final res = await _dio.get(
      "$backendUrl/users/asd3fd2faec",
      queryParameters: {"email": email},
    );
    return res.data['id'];
  }

  Future<Map<String, dynamic>?> createPatient(String name, String userId) async {
    final res = await _dio.post("/v1/add-patient-ext", data: {
      "name": name,
      "userId": userId,
    });
    return res.data['patient'];
  }

  Future<Map<String, dynamic>?> getPatientDetails(String patientId) async {
    final res = await _dio.get("/v1/patient-details/$patientId");
    return res.data;
  }

  Future<List<Map<String, dynamic>>> getPatientSessions(String patientId) async {
    final res = await _dio.get("/v1/fetch-session-by-patient/$patientId");
    return List<Map<String, dynamic>>.from(res.data['sessions'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getAllSessions(String userId) async {
    final res = await _dio.get("/v1/all-session", queryParameters: {"userId": userId});
    return List<Map<String, dynamic>>.from(res.data['sessions'] ?? []);
  }
}

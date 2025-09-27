import 'package:flutter/foundation.dart';
import 'package:medscribe/services/patient_api.dart';

class PatientProvider extends ChangeNotifier {
  final PatientsApi api;
  final String userId;

  PatientProvider({required this.api, required this.userId});

  bool _loading = false;
  List<Map<String, dynamic>> _patients = [];
  Map<String, dynamic>? _selectedPatient;
  List<Map<String, dynamic>> _sessions = [];
  String? _error;

  bool get loading => _loading;
  List<Map<String, dynamic>> get patients => _patients;
  Map<String, dynamic>? get selectedPatient => _selectedPatient;
  List<Map<String, dynamic>> get sessions => _sessions;
  String? get error => _error;

  Future<void> fetchPatients() async {
    _setLoading(true);
    try {
      _patients = await api.getPatients(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchPatientDetails(String patientId) async {
    _setLoading(true);
    try {
      _selectedPatient = await api.getPatientDetails(patientId);
      _sessions = await api.getPatientSessions(patientId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> createPatient(String name) async {
    _setLoading(true);
    try {
      final newPatient = await api.createPatient(name, userId);
      if (newPatient != null) {
        _patients.add(newPatient);
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchAllSessions() async {
    _setLoading(true);
    try {
      _sessions = await api.getAllSessions(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}

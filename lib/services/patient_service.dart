import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import 'package:flutter/foundation.dart';

class PatientService with ChangeNotifier {
  static const String _baseUrl = 'http://192.168.100.90:3002';

  List<Patient> _patients = [];
  bool _isLoading = false;

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Register new patient
  Future<Map<String, dynamic>> registerPatient(Patient patient) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: headers,
        body: json.encode(patient.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);

        // Add to local list
        if (data['patient'] != null) {
          final newPatient = Patient.fromJson(data['patient']);
          _patients.insert(0, newPatient);
        }

        _isLoading = false;
        notifyListeners();
        return data;
      }
      throw Exception('Failed to register patient: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error registerPatient: $e');
      }
      rethrow;
    }
  }

  // Get all patients with optional filters
  Future<List<Patient>> getPatients({
    String? status,
    String? poly,
    String? doctor,
    String? date,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final params = <String, String>{};
      if (status != null) params['status'] = status;
      if (poly != null) params['poly'] = poly;
      if (doctor != null) params['doctor'] = doctor;
      if (date != null) params['date'] = date;

      final uri = Uri.parse('$_baseUrl/patients').replace(
        queryParameters: params,
      );

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['patients'] != null && data['patients'] is List) {
          _patients = (data['patients'] as List)
              .map((json) => Patient.fromJson(json))
              .toList();
        }

        _isLoading = false;
        notifyListeners();
        return _patients;
      }
      throw Exception('Failed to load patients: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getPatients: $e');
      }
      rethrow;
    }
  }

  // Get patient by ID
  Future<Patient> getPatientById(int id) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/patients/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return Patient.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to load patient: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getPatientById: $e');
      }
      rethrow;
    }
  }

  // Update patient status
  Future<Patient> updatePatientStatus(int id, String status) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.put(
        Uri.parse('$_baseUrl/patients/$id/status'),
        headers: headers,
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final updatedPatient = Patient.fromJson(data['patient']);

        // Update in local list
        final index = _patients.indexWhere((p) => p.id == id);
        if (index != -1) {
          _patients[index] = updatedPatient;
        }

        _isLoading = false;
        notifyListeners();
        return updatedPatient;
      }
      throw Exception('Failed to update patient status: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error updatePatientStatus: $e');
      }
      rethrow;
    }
  }

  // Get queue statistics - FIXED VERSION (Fixed variable name)
  Future<Map<String, dynamic>> getQueueStats() async {
    try {
      // PERBAIKAN: Menggunakan _baseUrl bukan _patientBaseUrl
      final response = await http.get(
        Uri.parse('$_baseUrl/queue/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data is Map<String, dynamic>) {
          return data;
        }
      }

      // Default return jika data null
      return {
        'date': DateTime.now().toIso8601String().split('T')[0],
        'overall': {
          'total_patients': 0,
          'total_waiting': 0,
          'total_called': 0,
          'total_completed': 0,
        },
        'details': [],
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getQueueStats: $e');
      }
      return {
        'date': DateTime.now().toIso8601String().split('T')[0],
        'overall': {'total_patients': 0, 'total_waiting': 0, 'total_called': 0, 'total_completed': 0},
        'details': [],
      };
    }
  }

  // Get today's queue
  Future<List<Patient>> getTodayQueue() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/queue/today'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['patients'] != null && data['patients'] is List) {
          return (data['patients'] as List)
              .map((json) => Patient.fromJson(json))
              .toList();
        }
        return [];
      }
      throw Exception('Failed to load today queue: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getTodayQueue: $e');
      }
      rethrow;
    }
  }

  // Get next queue number
  Future<Map<String, dynamic>> getNextQueueNumber(String poly, String doctor) async {
    try {
      final uri = Uri.parse('$_baseUrl/queue/next').replace(
        queryParameters: {
          'poly': poly,
          'doctor': doctor,
        },
      );

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get next queue number: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getNextQueueNumber: $e');
      }
      rethrow;
    }
  }

  // Download PDF URL
  String getPdfDownloadUrl(int patientId) {
    return '$_baseUrl/download/$patientId';
  }

  // Health check
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Health check failed: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error healthCheck: $e');
      }
      rethrow;
    }
  }

  // Clear local data
  void clearLocalData() {
    _patients.clear();
    notifyListeners();
  }

  // Add patient to local list
  void addPatientLocally(Patient patient) {
    _patients.insert(0, patient);
    notifyListeners();
  }

  // Get patients by status
  List<Patient> getPatientsByStatus(String status) {
    return _patients.where((p) => p.status == status).toList();
  }

  // Get patients by poly
  List<Patient> getPatientsByPoly(String poly) {
    return _patients.where((p) => p.selectedPoly == poly).toList();
  }

  // Get patients by doctor
  List<Patient> getPatientsByDoctor(String doctor) {
    return _patients.where((p) => p.selectedDoctor == doctor).toList();
  }
}
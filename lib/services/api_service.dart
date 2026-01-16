import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import '../models/doctor.dart';
import '../models/poly.dart';
import '../models/admin.dart';
import '../models/queue.dart';

class ApiService extends ChangeNotifier {
  // ===========================================================================
  // PENTING: Jika menggunakan Emulator Android, ganti 'localhost' menjadi '10.0.2.2'
  // Jika menggunakan HP Fisik, ganti 'localhost' menjadi IP Laptop Anda (misal: 192.168.1.5)
  // ===========================================================================
  static const String _authBaseUrl = 'http://localhost:3001';
  static const String _patientBaseUrl = 'http://192.168.100.90:3002';
  static const String _adminBaseUrl = 'http://localhost:3003';
  static const String _queueBaseUrl = 'http://localhost:3004';

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============================
  // AUTH SERVICE (Port 3001)
  // ============================

  // Get all admins
  Future<List<Admin>> getAdmins() async {
    try {
      final response = await http.get(
        Uri.parse('$_authBaseUrl/admins'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['admins'] != null && data['admins'] is List) {
          return (data['admins'] as List)
              .map((json) => Admin.fromJson(json))
              .toList();
        }
        return [];
      }
      throw Exception('Failed to load admins: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getAdmins: $e');
      }
      return [];
    }
  }

  // Create admin
  Future<Admin> createAdmin(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse('$_authBaseUrl/admins'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Admin.fromJson(data['admin']);
      }
      throw Exception('Failed to create admin: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error createAdmin: $e');
      }
      rethrow;
    }
  }

  // Update admin
  Future<Admin> updateAdmin(String id, String email, String name) async {
    try {
      final response = await http.put(
        Uri.parse('$_authBaseUrl/admins/$id'),
        headers: headers,
        body: json.encode({
          'email': email,
          'name': name,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Admin.fromJson(data['admin']);
      }
      throw Exception('Failed to update admin: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updateAdmin: $e');
      }
      rethrow;
    }
  }

  // Delete admin
  Future<bool> deleteAdmin(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_authBaseUrl/admins/$id'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error deleteAdmin: $e');
      }
      return false;
    }
  }

  // ============================
  // PATIENT SERVICE (Port 3002)
  // ============================

  // Register patient
  Future<Map<String, dynamic>> registerPatient(Patient patient) async {
    try {
      final response = await http.post(
        Uri.parse('$_patientBaseUrl/register'),
        headers: headers,
        body: json.encode(patient.toJson()),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Failed to register patient: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error registerPatient: $e');
      }
      rethrow;
    }
  }

  // Get all patients - IMPROVED PARSING
  Future<List<Patient>> getPatients({
    String? status,
    String? poly,
    String? doctor,
    String? date,
  }) async {
    try {
      final params = <String, String>{};
      if (status != null) params['status'] = status;
      if (poly != null) params['poly'] = poly;
      if (doctor != null) params['doctor'] = doctor;
      if (date != null) params['date'] = date;

      final uri = Uri.parse('$_patientBaseUrl/patients').replace(
        queryParameters: params,
      );

      if (kDebugMode) print('🔍 Requesting Patients: $uri');

      final response = await http.get(uri, headers: headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null && data is Map<String, dynamic>) {
          // Mengambil key 'patients' sesuai JSON Anda
          final dynamic listData = data['patients'] ?? [];

          if (listData is List) {
            final patientsList = listData.map((patientJson) {
              try {
                // Konversi manual jika ada field tanggal yang formatnya GMT (HTTP Date)
                return Patient.fromJson(patientJson as Map<String, dynamic>);
              } catch (e) {
                if (kDebugMode) print('❌ Error parsing single patient: $e | Data: $patientJson');
                return null;
              }
            })
                .whereType<Patient>() // Menghilangkan data yang null karena error parsing
                .toList();

            if (kDebugMode) print('✅ Successfully parsed ${patientsList.length} patients');
            return patientsList;
          }
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('❌ Exception in getPatients: $e');
      return [];
    }
  }

  // Get patient by ID
  Future<Patient> getPatientById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_patientBaseUrl/patients/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return Patient.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to load patient: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getPatientById: $e');
      }
      rethrow;
    }
  }

  // Update patient status
  Future<Patient> updatePatientStatus(int id, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$_patientBaseUrl/patients/$id/status'),
        headers: headers,
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Patient.fromJson(data['patient']);
      }
      throw Exception('Failed to update patient status: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updatePatientStatus: $e');
      }
      rethrow;
    }
  }

  // Get queue statistics
  Future<Map<String, dynamic>> getQueueStats() async {
    try {
      final response = await http.get(
        Uri.parse('$_patientBaseUrl/queue/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) ?? {};
      }
      throw Exception('Failed to load queue stats: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getQueueStats: $e');
      }
      return {};
    }
  }

  // Download PDF
  Future<String> downloadPdf(int patientId) async {
    return '$_patientBaseUrl/download/$patientId';
  }

  // ============================
  // ADMIN SERVICE (Port 3003)
  // ============================

  // Get all doctors
  Future<List<Doctor>> getDoctors() async {
    try {
      final response = await http.get(
        Uri.parse('$_adminBaseUrl/doctors'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data is List) {
          return data.map((json) => Doctor.fromJson(json)).toList();
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getDoctors: $e');
      }
      return [];
    }
  }

  // Create doctor
  Future<Doctor> createDoctor(Doctor doctor) async {
    try {
      final response = await http.post(
        Uri.parse('$_adminBaseUrl/doctors'),
        headers: headers,
        body: json.encode(doctor.toJson()),
      );

      if (response.statusCode == 201) {
        return Doctor.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to create doctor: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error createDoctor: $e');
      }
      rethrow;
    }
  }

  // Update doctor
  Future<Doctor> updateDoctor(int id, Doctor doctor) async {
    try {
      final response = await http.put(
        Uri.parse('$_adminBaseUrl/doctors/$id'),
        headers: headers,
        body: json.encode(doctor.toJson()),
      );

      if (response.statusCode == 200) {
        return Doctor.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to update doctor: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updateDoctor: $e');
      }
      rethrow;
    }
  }

  // Delete doctor
  Future<bool> deleteDoctor(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_adminBaseUrl/doctors/$id'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error deleteDoctor: $e');
      }
      return false;
    }
  }

  // Get all poly
  Future<List<Poly>> getPoly() async {
    try {
      final response = await http.get(
        Uri.parse('$_adminBaseUrl/poly'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data is List) {
          return data.map((json) => Poly.fromJson(json)).toList();
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getPoly: $e');
      }
      return [];
    }
  }

  // Create poly
  Future<Poly> createPoly(Poly poly) async {
    try {
      final response = await http.post(
        Uri.parse('$_adminBaseUrl/poly'),
        headers: headers,
        body: json.encode(poly.toJson()),
      );

      if (response.statusCode == 201) {
        return Poly.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to create poly: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error createPoly: $e');
      }
      rethrow;
    }
  }

  // Update poly
  Future<Poly> updatePoly(int id, Poly poly) async {
    try {
      final response = await http.put(
        Uri.parse('$_adminBaseUrl/poly/$id'),
        headers: headers,
        body: json.encode(poly.toJson()),
      );

      if (response.statusCode == 200) {
        return Poly.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to update poly: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updatePoly: $e');
      }
      rethrow;
    }
  }

  // Delete poly
  Future<bool> deletePoly(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_adminBaseUrl/poly/$id'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error deletePoly: $e');
      }
      return false;
    }
  }

  // ============================
  // QUEUE SERVICE (Port 3004)
  // ============================

  // Call patient
  Future<Map<String, dynamic>> callPatient({
    required int patientId,
    required int queueNumber,
    required String patientName,
    required String polyName,
    required String doctorName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_queueBaseUrl/call'),
        headers: headers,
        body: json.encode({
          'patient_id': patientId,
          'queue_number': queueNumber,
          'patient_name': patientName,
          'poly_name': polyName,
          'doctor_name': doctorName,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to call patient: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error callPatient: $e');
      }
      rethrow;
    }
  }

  // Complete patient
  Future<Map<String, dynamic>> completePatient(int patientId) async {
    try {
      final response = await http.post(
        Uri.parse('$_queueBaseUrl/complete'),
        headers: headers,
        body: json.encode({'patient_id': patientId}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to complete patient: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error completePatient: $e');
      }
      rethrow;
    }
  }

  // Get active calls
  Future<List<QueueItem>> getActiveCalls() async {
    try {
      final response = await http.get(
        Uri.parse('$_queueBaseUrl/active'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['active_calls'] != null && data['active_calls'] is List) {
          return (data['active_calls'] as List)
              .map((json) => QueueItem.fromJson(json))
              .toList();
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getActiveCalls: $e');
      }
      return [];
    }
  }

  // Get all queue items
  Future<List<QueueItem>> getAllQueueItems() async {
    try {
      final response = await http.get(
        Uri.parse('$_queueBaseUrl/all'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['queue_items'] != null && data['queue_items'] is List) {
          return (data['queue_items'] as List)
              .map((json) => QueueItem.fromJson(json))
              .toList();
        }
        return [];
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getAllQueueItems: $e');
      }
      return [];
    }
  }

  // Get queue statistics - FIXED
  Future<QueueStats> getQueueStatistics() async {
    try {
      final response = await http.get(
        Uri.parse('$_queueBaseUrl/stats'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['stats'] != null) {
          final statsData = data['stats'];
          if (statsData is Map<String, dynamic>) {
            return QueueStats.fromJson(statsData);
          }
        }
      }
      // Return manual empty stats object
      return QueueStats(
        totalPatients: 0,
        waiting: 0,
        called: 0,
        completed: 0,
        activeCalls: 0,
        currentQueue: null,
      );
    } catch (e) {
      if (kDebugMode) print('Error getQueueStatistics: $e');
      return QueueStats(
        totalPatients: 0,
        waiting: 0,
        called: 0,
        completed: 0,
        activeCalls: 0,
        currentQueue: null,
      );
    }
  }

  // Get next patient in queue
  Future<Map<String, dynamic>> getNextInQueue(String poly, String doctor) async {
    try {
      final response = await http.get(
        Uri.parse('$_queueBaseUrl/next/$poly/$doctor'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) ?? {};
      }
      return {};
    } catch (e) {
      if (kDebugMode) {
        print('Error getNextInQueue: $e');
      }
      return {};
    }
  }

  // Clear queue data
  Future<bool> clearQueueData() async {
    try {
      final response = await http.delete(
        Uri.parse('$_queueBaseUrl/clear'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearQueueData: $e');
      }
      return false;
    }
  }

  // Health check for all services
  Future<Map<String, bool>> checkServicesHealth() async {
    final services = {
      'auth': '$_authBaseUrl/health',
      'patient': '$_patientBaseUrl/health',
      'admin': '$_adminBaseUrl/health',
      'queue': '$_queueBaseUrl/health',
    };

    final results = <String, bool>{};

    for (final entry in services.entries) {
      try {
        final response = await http.get(
          Uri.parse(entry.value),
          headers: headers,
        ).timeout(const Duration(seconds: 5));

        results[entry.key] = response.statusCode == 200;
      } catch (e) {
        results[entry.key] = false;
      }
    }

    return results;
  }
}
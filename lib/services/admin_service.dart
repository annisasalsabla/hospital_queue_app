import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/doctor.dart';
import '../models/poly.dart';
import 'package:flutter/foundation.dart';

class AdminService with ChangeNotifier {
  static const String _baseUrl = 'http://localhost:3003';

  List<Doctor> _doctors = [];
  List<Poly> _poly = [];
  bool _isLoading = false;

  List<Doctor> get doctors => _doctors;
  List<Poly> get poly => _poly;
  bool get isLoading => _isLoading;

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get all doctors
  Future<List<Doctor>> getDoctors() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/doctors'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        _doctors = (json.decode(response.body) as List)
            .map((json) => Doctor.fromJson(json))
            .toList();

        _isLoading = false;
        notifyListeners();
        return _doctors;
      }
      throw Exception('Failed to load doctors: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getDoctors: $e');
      }
      rethrow;
    }
  }

  // Create doctor
  Future<Doctor> createDoctor(Doctor doctor) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$_baseUrl/doctors'),
        headers: headers,
        body: json.encode(doctor.toJson()),
      );

      if (response.statusCode == 201) {
        final newDoctor = Doctor.fromJson(json.decode(response.body));
        _doctors.add(newDoctor);

        _isLoading = false;
        notifyListeners();
        return newDoctor;
      }
      throw Exception('Failed to create doctor: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error createDoctor: $e');
      }
      rethrow;
    }
  }

  // Update doctor
  Future<Doctor> updateDoctor(int id, Doctor doctor) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.put(
        Uri.parse('$_baseUrl/doctors/$id'),
        headers: headers,
        body: json.encode(doctor.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedDoctor = Doctor.fromJson(json.decode(response.body));

        // Update in local list
        final index = _doctors.indexWhere((d) => d.id == id);
        if (index != -1) {
          _doctors[index] = updatedDoctor;
        }

        _isLoading = false;
        notifyListeners();
        return updatedDoctor;
      }
      throw Exception('Failed to update doctor: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error updateDoctor: $e');
      }
      rethrow;
    }
  }

  // Delete doctor
  Future<bool> deleteDoctor(int id) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.delete(
        Uri.parse('$_baseUrl/doctors/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        // Remove from local list
        _doctors.removeWhere((d) => d.id == id);

        _isLoading = false;
        notifyListeners();
        return true;
      }
      throw Exception('Failed to delete doctor: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error deleteDoctor: $e');
      }
      rethrow;
    }
  }

  // Get all poly
  Future<List<Poly>> getPoly() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/poly'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        _poly = (json.decode(response.body) as List)
            .map((json) => Poly.fromJson(json))
            .toList();

        _isLoading = false;
        notifyListeners();
        return _poly;
      }
      throw Exception('Failed to load poly: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getPoly: $e');
      }
      rethrow;
    }
  }

  // Create poly
  Future<Poly> createPoly(Poly poly) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$_baseUrl/poly'),
        headers: headers,
        body: json.encode(poly.toJson()),
      );

      if (response.statusCode == 201) {
        final newPoly = Poly.fromJson(json.decode(response.body));
        _poly.add(newPoly);

        _isLoading = false;
        notifyListeners();
        return newPoly;
      }
      throw Exception('Failed to create poly: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error createPoly: $e');
      }
      rethrow;
    }
  }

  // Update poly
  Future<Poly> updatePoly(int id, Poly poly) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.put(
        Uri.parse('$_baseUrl/poly/$id'),
        headers: headers,
        body: json.encode(poly.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedPoly = Poly.fromJson(json.decode(response.body));

        // Update in local list
        final index = _poly.indexWhere((p) => p.id == id);
        if (index != -1) {
          _poly[index] = updatedPoly;
        }

        _isLoading = false;
        notifyListeners();
        return updatedPoly;
      }
      throw Exception('Failed to update poly: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error updatePoly: $e');
      }
      rethrow;
    }
  }

  // Delete poly
  Future<bool> deletePoly(int id) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.delete(
        Uri.parse('$_baseUrl/poly/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        // Remove from local list
        _poly.removeWhere((p) => p.id == id);

        _isLoading = false;
        notifyListeners();
        return true;
      }
      throw Exception('Failed to delete poly: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error deletePoly: $e');
      }
      rethrow;
    }
  }

  // Get patient queue (from admin perspective)
  Future<List<Map<String, dynamic>>> getPatientQueue() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/queue'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      }
      throw Exception('Failed to load patient queue: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getPatientQueue: $e');
      }
      rethrow;
    }
  }

  // Update patient status (admin endpoint)
  Future<Map<String, dynamic>> updatePatientStatusAdmin(int id, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/queue/$id/status'),
        headers: headers,
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to update patient status: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updatePatientStatusAdmin: $e');
      }
      rethrow;
    }
  }

  // Get queue statistics (admin endpoint)
  Future<Map<String, dynamic>> getQueueStatistics() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/queue/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to load queue statistics: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getQueueStatistics: $e');
      }
      rethrow;
    }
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

  // Get doctor by ID
  Doctor? getDoctorById(int id) {
    try {
      return _doctors.firstWhere((doctor) => doctor.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get poly by ID
  Poly? getPolyById(int id) {
    try {
      return _poly.firstWhere((poly) => poly.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get doctors by poly
  List<Doctor> getDoctorsByPoly(String polyName) {
    return _doctors.where((doctor) => doctor.poly == polyName).toList();
  }

  // Clear local data
  void clearLocalData() {
    _doctors.clear();
    _poly.clear();
    notifyListeners();
  }

  // Add doctor locally (for testing)
  void addDoctorLocally(Doctor doctor) {
    _doctors.add(doctor);
    notifyListeners();
  }

  // Add poly locally (for testing)
  void addPolyLocally(Poly poly) {
    _poly.add(poly);
    notifyListeners();
  }
}
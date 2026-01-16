import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/queue.dart';
import 'package:flutter/foundation.dart';

class QueueService with ChangeNotifier {
  static const String _baseUrl = 'http://localhost:3004';

  List<QueueItem> _activeCalls = [];
  List<QueueItem> _allQueueItems = [];
  QueueStats? _queueStats;
  bool _isLoading = false;

  List<QueueItem> get activeCalls => _activeCalls;
  List<QueueItem> get allQueueItems => _allQueueItems;
  QueueStats? get queueStats => _queueStats;
  bool get isLoading => _isLoading;

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Call patient
  Future<Map<String, dynamic>> callPatient({
    required int patientId,
    required int queueNumber,
    required String patientName,
    required String polyName,
    required String doctorName,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$_baseUrl/call'),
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
        final data = json.decode(response.body);

        // Refresh active calls
        await getActiveCalls();

        _isLoading = false;
        notifyListeners();
        return data;
      }
      throw Exception('Failed to call patient: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error callPatient: $e');
      }
      rethrow;
    }
  }

  // Complete patient
  Future<Map<String, dynamic>> completePatient(int patientId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.post(
        Uri.parse('$_baseUrl/complete'),
        headers: headers,
        body: json.encode({'patient_id': patientId}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Refresh active calls
        await getActiveCalls();

        _isLoading = false;
        notifyListeners();
        return data;
      }
      throw Exception('Failed to complete patient: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error completePatient: $e');
      }
      rethrow;
    }
  }

  // Get active calls
  Future<List<QueueItem>> getActiveCalls() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/active'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['active_calls'] != null) {
          _activeCalls = (data['active_calls'] as List)
              .map((json) => QueueItem.fromJson(json))
              .toList();
        }

        _isLoading = false;
        notifyListeners();
        return _activeCalls;
      }
      throw Exception('Failed to load active calls: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getActiveCalls: $e');
      }
      rethrow;
    }
  }

  // Get all queue items
  Future<List<QueueItem>> getAllQueueItems() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/all'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['queue_items'] != null) {
          _allQueueItems = (data['queue_items'] as List)
              .map((json) => QueueItem.fromJson(json))
              .toList();
        }

        _isLoading = false;
        notifyListeners();
        return _allQueueItems;
      }
      throw Exception('Failed to load queue items: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getAllQueueItems: $e');
      }
      rethrow;
    }
  }

  // Get queue statistics
  Future<QueueStats> getQueueStatistics() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$_baseUrl/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _queueStats = QueueStats.fromJson(data['stats']);

        _isLoading = false;
        notifyListeners();
        return _queueStats!;
      }
      throw Exception('Failed to load queue statistics: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error getQueueStatistics: $e');
      }
      rethrow;
    }
  }

  // Get next patient in queue
  Future<Map<String, dynamic>> getNextInQueue(String poly, String doctor) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/next/$poly/$doctor'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get next patient: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getNextInQueue: $e');
      }
      rethrow;
    }
  }

  // Clear queue data
  Future<bool> clearQueueData() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await http.delete(
        Uri.parse('$_baseUrl/clear'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        // Clear local data
        _activeCalls.clear();
        _allQueueItems.clear();
        _queueStats = null;

        _isLoading = false;
        notifyListeners();
        return true;
      }
      throw Exception('Failed to clear queue data: ${response.statusCode}');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error clearQueueData: $e');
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

  // Get service info
  Future<Map<String, dynamic>> getServiceInfo() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get service info: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getServiceInfo: $e');
      }
      rethrow;
    }
  }

  // Find queue item by patient ID
  QueueItem? findQueueItemByPatientId(int patientId) {
    try {
      return _allQueueItems.firstWhere(
            (item) => item.patientId == patientId,
      );
    } catch (e) {
      return null;
    }
  }

  // Get active calls by poly
  List<QueueItem> getActiveCallsByPoly(String polyName) {
    return _activeCalls.where((call) => call.polyName == polyName).toList();
  }

  // Get active calls by doctor
  List<QueueItem> getActiveCallsByDoctor(String doctorName) {
    return _activeCalls.where((call) => call.doctorName == doctorName).toList();
  }

  // Clear local data
  void clearLocalData() {
    _activeCalls.clear();
    _allQueueItems.clear();
    _queueStats = null;
    notifyListeners();
  }

  // Add active call locally (for testing)
  void addActiveCallLocally(QueueItem queueItem) {
    _activeCalls.add(queueItem);
    notifyListeners();
  }

  // Remove active call by patient ID
  void removeActiveCall(int patientId) {
    _activeCalls.removeWhere((call) => call.patientId == patientId);
    notifyListeners();
  }

  // Update queue stats locally
  void updateQueueStats(QueueStats stats) {
    _queueStats = stats;
    notifyListeners();
  }
}
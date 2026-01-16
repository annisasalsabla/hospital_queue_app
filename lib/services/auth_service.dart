import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';
import 'package:flutter/foundation.dart';

class AuthService with ChangeNotifier {
  static const String _baseUrl = 'http://localhost:3001';

  Admin? _currentAdmin;
  bool _isAuthenticated = false;

  Admin? get currentAdmin => _currentAdmin;
  bool get isAuthenticated => _isAuthenticated;

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Initialize - Check if we can access admin endpoints
  Future<void> initialize() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Auth service initialization error: $e');
      }
      _isAuthenticated = false;
    }
    notifyListeners();
  }

  // Register admin
  Future<Admin> registerAdmin(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final admin = Admin.fromJson(data['admin']);
        _currentAdmin = admin;
        _isAuthenticated = true;
        notifyListeners();
        return admin;
      }
      throw Exception('Failed to register admin: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error registerAdmin: $e');
      }
      rethrow;
    }
  }

  // Login admin (simplified - just check service availability)
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final admin = Admin.fromJson(data['admin'] ?? {});
        _currentAdmin = admin;
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error login: $e');
      }
      return false;
    }
  }

  // Update profile
  Future<Admin> updateProfile(String email, String name, {String? password}) async {
    try {
      final body = <String, dynamic>{
        'email': email,
        'name': name,
      };

      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/profile'),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final admin = Admin.fromJson(data['admin']);
        _currentAdmin = admin;
        notifyListeners();
        return admin;
      }
      throw Exception('Failed to update profile: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error updateProfile: $e');
      }
      rethrow;
    }
  }

  // Get profile
  Future<Admin> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/profile'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final admin = Admin.fromJson(json.decode(response.body));
        _currentAdmin = admin;
        notifyListeners();
        return admin;
      }
      throw Exception('Failed to get profile: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getProfile: $e');
      }
      rethrow;
    }
  }

  // Logout
  void logout() {
    _currentAdmin = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  // Verify token (for future implementation)
  Future<bool> verifyToken(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/verify'),
        headers: {
          ...headers,
          'Authorization': 'Bearer $token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error verifyToken: $e');
      }
      return false;
    }
  }

  // Get all admins (for admin management)
  Future<List<Admin>> getAllAdmins() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/admins'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['admins'] != null) {
          return (data['admins'] as List)
              .map((json) => Admin.fromJson(json))
              .toList();
        }
      }
      throw Exception('Failed to load admins: ${response.statusCode}');
    } catch (e) {
      if (kDebugMode) {
        print('Error getAllAdmins: $e');
      }
      rethrow;
    }
  }

  // Create new admin
  Future<Admin> createAdmin(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/admins'),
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

  // Update admin by ID
  Future<Admin> updateAdmin(String id, String email, String name) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/admins/$id'),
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
        Uri.parse('$_baseUrl/admins/$id'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error deleteAdmin: $e');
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
}
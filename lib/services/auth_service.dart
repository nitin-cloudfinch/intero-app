import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/auth_response.dart';
import '../models/user.dart';

/// Service for handling authentication and session management.
class AuthService {
  static const String _tokenKey = 'access_token';
  static const String _userKey = 'user_data';
  
  // Base URL for the API - update for different environments
  static const String baseUrl = 'http://localhost:8000';
  
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static User? _currentUser;

  /// Initialize AuthService (call during app startup)
  static Future<void> init() async {
    // Try to load cached user data
    final userData = await _storage.read(key: _userKey);
    if (userData != null) {
      try {
        _currentUser = User.fromJson(jsonDecode(userData));
      } catch (_) {
        // Invalid cached data, clear it
        await _storage.delete(key: _userKey);
      }
    }
  }

  /// Login with email and password.
  /// Returns AuthResponse with user data and token on success.
  static Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'X-Client-Type': 'mobile', // Important: triggers token in response
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final authResponse = AuthResponse.fromJson(data);

      if (authResponse.success && authResponse.accessToken != null) {
        // Store token securely
        await _storage.write(key: _tokenKey, value: authResponse.accessToken);
        
        // Cache user data
        if (authResponse.user != null) {
          _currentUser = authResponse.user;
          await _storage.write(
            key: _userKey,
            value: jsonEncode(authResponse.user!.toJson()),
          );
        }
      }

      return authResponse;
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Connection error: ${e.toString()}',
      );
    }
  }

  /// Logout and clear all stored auth data.
  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
    _currentUser = null;
  }

  /// Get the stored access token.
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Check if user is currently logged in (has a stored token).
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get the current user (from cache).
  static User? get currentUser => _currentUser;

  /// Get auth headers for authenticated API requests.
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Fetch current user from the server (validates token).
  static Future<User?> fetchCurrentUser() async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/auth/me'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          _currentUser = User.fromJson(data['data']);
          await _storage.write(
            key: _userKey,
            value: jsonEncode(_currentUser!.toJson()),
          );
          return _currentUser;
        }
      }
      
      // Token invalid or expired - clear auth data
      if (response.statusCode == 401) {
        await logout();
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
}

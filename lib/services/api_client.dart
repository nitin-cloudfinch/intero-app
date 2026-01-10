import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// Centralized API client with automatic authentication header injection.
class ApiClient {
  /// Make an authenticated GET request.
  static Future<http.Response> get(String endpoint) async {
    final headers = await AuthService.getAuthHeaders();
    return http.get(
      Uri.parse('${AuthService.baseUrl}$endpoint'),
      headers: headers,
    );
  }

  /// Make an authenticated POST request.
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    return http.post(
      Uri.parse('${AuthService.baseUrl}$endpoint'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  /// Make an authenticated PUT request.
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    return http.put(
      Uri.parse('${AuthService.baseUrl}$endpoint'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  /// Make an authenticated DELETE request.
  static Future<http.Response> delete(String endpoint) async {
    final headers = await AuthService.getAuthHeaders();
    return http.delete(
      Uri.parse('${AuthService.baseUrl}$endpoint'),
      headers: headers,
    );
  }

  /// Make an authenticated multipart request (for file uploads).
  static Future<http.StreamedResponse> uploadFile(
    String endpoint,
    String filePath,
    String fieldName, {
    Map<String, String>? additionalFields,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AuthService.baseUrl}$endpoint'),
    );
    
    request.headers.addAll(headers);
    request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    
    if (additionalFields != null) {
      request.fields.addAll(additionalFields);
    }
    
    return request.send();
  }
}

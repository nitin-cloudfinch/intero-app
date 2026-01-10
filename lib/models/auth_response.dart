import 'user.dart';

/// Response model for authentication API calls.
class AuthResponse {
  /// Whether the request was successful.
  final bool success;

  /// Message from the server (success or error message).
  final String message;

  /// Authenticated user data (null if login failed).
  final User? user;

  /// Access token for authenticated requests (null if login failed).
  final String? accessToken;

  const AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.accessToken,
  });

  /// Create an AuthResponse from API JSON response.
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] as bool? ?? false;
    final data = json['data'] as Map<String, dynamic>?;

    User? user;
    String? accessToken;

    if (success && data != null) {
      user = User.fromJson(data);
      accessToken = data['access_token'] as String?;
    }

    return AuthResponse(
      success: success,
      message: json['message'] as String? ?? '',
      user: user,
      accessToken: accessToken,
    );
  }
}

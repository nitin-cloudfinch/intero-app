/// User model representing the authenticated user.
class User {
  /// Unique identifier for the user.
  final String userId;

  /// User's email address.
  final String email;

  /// ID of the organization the user belongs to.
  final String organizationId;

  const User({
    required this.userId,
    required this.email,
    required this.organizationId,
  });

  /// Create a User from a JSON map.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] as String,
      email: json['email'] as String,
      organizationId: json['organization_id'] as String,
    );
  }

  /// Convert User to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'organization_id': organizationId,
    };
  }
}

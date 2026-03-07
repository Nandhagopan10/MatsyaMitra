import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// User Model
/// 
/// Represents a user in the application
class UserModel {
  final String id;
  final String email;
  final String? phone;
  final String? fullName;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  
  UserModel({
    required this.id,
    required this.email,
    this.phone,
    this.fullName,
    required this.createdAt,
    this.lastLoginAt,
  });
  
  /// Create from Supabase User
  factory UserModel.fromSupabaseUser(supabase.User user) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      phone: user.phone,
      fullName: user.userMetadata?['full_name'] as String?,
      createdAt: DateTime.parse(user.createdAt),
      lastLoginAt: user.lastSignInAt != null 
          ? DateTime.parse(user.lastSignInAt!)
          : null,
    );
  }
  
  /// Create from database JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      fullName: json['full_name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
    );
  }
  
  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'full_name': fullName,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }
  
  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, fullName: $fullName)';
  }
}

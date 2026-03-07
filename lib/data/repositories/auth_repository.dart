import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../../core/config/supabase_config.dart';

/// Authentication Repository
///
/// Handles all authentication operations including:
/// - OTP login (send + verify)
/// - Session management
/// - Sign out
/// - Auth state changes
class AuthRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  /// Send OTP to email
  ///
  /// Returns true if OTP was sent successfully
  Future<bool> sendOTP({required String email}) async {
    try {
      await _supabase.auth.signInWithOtp(
        email: email,
        emailRedirectTo: null, // No redirect needed for mobile
      );

      debugPrint('[AuthRepository] OTP sent to $email');
      return true;
    } catch (e) {
      debugPrint('[AuthRepository] Error sending OTP: $e');
      rethrow;
    }
  }

  /// Verify OTP and sign in
  ///
  /// Returns UserModel if verification successful
  Future<UserModel> verifyOTP({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.email,
      );

      if (response.user == null) {
        throw Exception('Verification failed: No user returned');
      }

      debugPrint('[AuthRepository] OTP verified for ${response.user!.email}');

      // Update last login time in users table
      await _updateLastLogin(response.user!.id);

      return UserModel.fromSupabaseUser(response.user!);
    } catch (e) {
      debugPrint('[AuthRepository] Error verifying OTP: $e');
      rethrow;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
      debugPrint('[AuthRepository] User signed out');
    } catch (e) {
      debugPrint('[AuthRepository] Error signing out: $e');
      rethrow;
    }
  }

  /// Get current user
  UserModel? get currentUser {
    final user = _supabase.auth.currentUser;
    return user != null ? UserModel.fromSupabaseUser(user) : null;
  }

  /// Check if user is authenticated
  bool get isAuthenticated {
    return _supabase.auth.currentUser != null;
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges {
    return _supabase.auth.onAuthStateChange;
  }

  /// Get current session
  Session? get currentSession {
    return _supabase.auth.currentSession;
  }

  /// Refresh session
  Future<void> refreshSession() async {
    try {
      await _supabase.auth.refreshSession();
      debugPrint('[AuthRepository] Session refreshed');
    } catch (e) {
      debugPrint('[AuthRepository] Error refreshing session: $e');
      rethrow;
    }
  }

  /// Update last login time in users table
  Future<void> _updateLastLogin(String userId) async {
    try {
      await _supabase
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (e) {
      // Non-critical error, just log it
      debugPrint('[AuthRepository] Error updating last login: $e');
    }
  }

  /// Get user profile from database
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      debugPrint('[AuthRepository] Error getting user profile: $e');
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? phone,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;

      await _supabase.from('users').update(updates).eq('id', userId);

      debugPrint('[AuthRepository] User profile updated');
    } catch (e) {
      debugPrint('[AuthRepository] Error updating profile: $e');
      rethrow;
    }
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Supabase Configuration and Initialization
///
/// This class handles:
/// - Loading credentials from env.json
/// - Initializing Supabase client
/// - Providing global access to Supabase instance
class SupabaseConfig {
  static SupabaseClient? _client;

  /// Get the Supabase client instance
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception(
        'Supabase not initialized. Call SupabaseConfig.initialize() first.',
      );
    }
    return _client!;
  }

  /// Initialize Supabase with credentials from env.json
  static Future<void> initialize() async {
    try {
      // Load env.json
      final String envString = await rootBundle.loadString('env.json');
      final Map<String, dynamic> env = json.decode(envString);

      final String supabaseUrl = env['SUPABASE_URL'] as String;
      final String supabaseAnonKey = env['SUPABASE_ANON_KEY'] as String;

      // Initialize Supabase
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          autoRefreshToken: true,
        ),
        realtimeClientOptions: const RealtimeClientOptions(
          logLevel: RealtimeLogLevel.info,
        ),
        storageOptions: const StorageClientOptions(retryAttempts: 3),
      );

      _client = Supabase.instance.client;

      debugPrint('[SupabaseConfig] Initialized successfully');
      debugPrint('[SupabaseConfig] URL: $supabaseUrl');
    } catch (e) {
      debugPrint('[SupabaseConfig] Initialization failed: $e');
      rethrow;
    }
  }

  /// Check if user is authenticated
  static bool get isAuthenticated {
    return _client?.auth.currentUser != null;
  }

  /// Get current user
  static User? get currentUser {
    return _client?.auth.currentUser;
  }

  /// Get current user ID
  static String? get currentUserId {
    return _client?.auth.currentUser?.id;
  }

  /// Listen to auth state changes
  static Stream<AuthState> get authStateChanges {
    if (_client == null) {
      throw Exception('Supabase not initialized');
    }
    return _client!.auth.onAuthStateChange;
  }
}

/// Convenience getter for Supabase client
SupabaseClient get supabase => SupabaseConfig.client;

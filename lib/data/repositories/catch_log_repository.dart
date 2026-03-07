import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/catch_log_model.dart';
import '../../core/config/supabase_config.dart';
import 'storage_repository.dart';

/// Catch Log Repository
///
/// Handles all catch log operations including:
/// - Creating catch logs
/// - Fetching user's catches
/// - Updating catches
/// - Deleting catches
/// - Photo upload integration
class CatchLogRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;
  final StorageRepository _storage = StorageRepository();
  final _uuid = const Uuid();

  /// Create a new catch log
  ///
  /// If [photoFile] is provided, uploads it to storage first
  Future<CatchLogModel> createCatchLog({
    required String zoneId,
    required String species,
    required double weight,
    String? notes,
    File? photoFile,
    DateTime? timestamp,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Generate catch ID
      final catchId = _uuid.v4();

      // Upload photo if provided
      String? photoUrl;
      if (photoFile != null) {
        photoUrl = await _storage.uploadCatchPhoto(
          catchId: catchId,
          imageFile: photoFile,
        );
      }

      // Insert catch log
      final catchData = {
        'id': catchId,
        'user_id': userId,
        'zone_id': zoneId,
        'species': species,
        'weight': weight,
        'timestamp': (timestamp ?? DateTime.now()).toIso8601String(),
        'notes': notes,
        'photo_url': photoUrl,
      };

      final response = await _supabase
          .from('catch_logs')
          .insert(catchData)
          .select()
          .single();

      debugPrint('[CatchLogRepository] Created catch log: $catchId');
      return CatchLogModel.fromJson(response);
    } catch (e) {
      debugPrint('[CatchLogRepository] Error creating catch log: $e');
      rethrow;
    }
  }

  /// Get all catch logs for current user
  ///
  /// Results are ordered by timestamp (newest first)
  /// Supports pagination with [limit] and [offset]
  Future<List<CatchLogModel>> getUserCatchLogs({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('catch_logs')
          .select()
          .eq('user_id', userId)
          .order('timestamp', ascending: false)
          .range(offset, offset + limit - 1);

      final catches = response
          .map((json) => CatchLogModel.fromJson(json))
          .toList();

      debugPrint('[CatchLogRepository] Fetched ${catches.length} catch logs');
      return catches;
    } catch (e) {
      debugPrint('[CatchLogRepository] Error fetching catch logs: $e');
      rethrow;
    }
  }

  /// Get catch logs for a specific zone
  Future<List<CatchLogModel>> getCatchLogsByZone({
    required String zoneId,
    int limit = 50,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('catch_logs')
          .select()
          .eq('user_id', userId)
          .eq('zone_id', zoneId)
          .order('timestamp', ascending: false)
          .limit(limit);

      final catches = response
          .map((json) => CatchLogModel.fromJson(json))
          .toList();

      debugPrint(
        '[CatchLogRepository] Fetched ${catches.length} catches for zone $zoneId',
      );
      return catches;
    } catch (e) {
      debugPrint('[CatchLogRepository] Error fetching zone catches: $e');
      rethrow;
    }
  }

  /// Update a catch log
  Future<CatchLogModel> updateCatchLog({
    required String catchId,
    String? species,
    double? weight,
    String? notes,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (species != null) updates['species'] = species;
      if (weight != null) updates['weight'] = weight;
      if (notes != null) updates['notes'] = notes;

      final response = await _supabase
          .from('catch_logs')
          .update(updates)
          .eq('id', catchId)
          .select()
          .single();

      debugPrint('[CatchLogRepository] Updated catch log: $catchId');
      return CatchLogModel.fromJson(response);
    } catch (e) {
      debugPrint('[CatchLogRepository] Error updating catch log: $e');
      rethrow;
    }
  }

  /// Delete a catch log
  ///
  /// Also deletes associated photos from storage
  Future<void> deleteCatchLog(String catchId) async {
    try {
      // Get catch log to find photos
      final response = await _supabase
          .from('catch_logs')
          .select()
          .eq('id', catchId)
          .maybeSingle();

      if (response != null) {
        final catchLog = CatchLogModel.fromJson(response);

        // Delete photos from storage
        for (final photoUrl in catchLog.allPhotoUrls) {
          await _storage.deletePhoto(photoUrl);
        }
      }

      // Delete catch log
      await _supabase.from('catch_logs').delete().eq('id', catchId);

      debugPrint('[CatchLogRepository] Deleted catch log: $catchId');
    } catch (e) {
      debugPrint('[CatchLogRepository] Error deleting catch log: $e');
      rethrow;
    }
  }

  /// Get catch statistics for user
  Future<Map<String, dynamic>> getUserStatistics() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final catches = await getUserCatchLogs(limit: 1000);

      final totalCatches = catches.length;
      final totalWeight = catches.fold<double>(
        0,
        (sum, catch_) => sum + catch_.weight,
      );

      final speciesCount = <String, int>{};
      for (final catch_ in catches) {
        speciesCount[catch_.species] = (speciesCount[catch_.species] ?? 0) + 1;
      }

      return {
        'total_catches': totalCatches,
        'total_weight': totalWeight,
        'species_count': speciesCount,
        'average_weight': totalCatches > 0 ? totalWeight / totalCatches : 0,
      };
    } catch (e) {
      debugPrint('[CatchLogRepository] Error getting statistics: $e');
      rethrow;
    }
  }

  /// Subscribe to realtime catch log updates
  Stream<List<CatchLogModel>> subscribeToCatchLogs() {
    final userId = SupabaseConfig.currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    return _supabase
        .from('catch_logs')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('timestamp', ascending: false)
        .map(
          (data) => data.map((json) => CatchLogModel.fromJson(json)).toList(),
        );
  }
}

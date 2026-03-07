import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/prediction_model.dart';
import '../../core/config/supabase_config.dart';
import '../local/cache_service.dart';

/// Prediction Repository
///
/// Handles all prediction-related operations including:
/// - Fetching predictions from database
/// - Calling Edge Function for new predictions
/// - Offline caching
/// - Realtime subscriptions
class PredictionRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;
  final CacheService _cache = CacheService();

  /// Fetch predictions for a zone
  ///
  /// If [useCache] is true, tries cache first, then fetches from server
  /// If [date] is null, fetches today's prediction
  Future<List<PredictionModel>> getPredictions({
    required String zoneId,
    DateTime? date,
    bool useCache = true,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final dateStr = targetDate.toIso8601String().split('T')[0];

      // Try cache first if enabled
      if (useCache) {
        final cached = await _cache.getCachedPrediction(zoneId, targetDate);
        if (cached != null) {
          debugPrint(
            '[PredictionRepository] Returning cached prediction for $zoneId',
          );
          return [cached];
        }
      }

      // Fetch from database
      final response = await _supabase
          .from('predictions')
          .select()
          .eq('zone_id', zoneId)
          .eq('date', dateStr)
          .order('created_at', ascending: false);

      final predictions = response
          .map((json) => PredictionModel.fromJson(json))
          .toList();

      // Cache the result
      if (predictions.isNotEmpty) {
        await _cache.cachePrediction(predictions.first);
      }

      debugPrint(
        '[PredictionRepository] Fetched ${predictions.length} predictions for $zoneId',
      );
      return predictions;
    } catch (e) {
      debugPrint('[PredictionRepository] Error fetching predictions: $e');

      // Try cache as fallback
      if (useCache) {
        final cached = await _cache.getCachedPrediction(
          zoneId,
          date ?? DateTime.now(),
        );
        if (cached != null) {
          debugPrint(
            '[PredictionRepository] Returning cached prediction (fallback)',
          );
          return [cached];
        }
      }

      rethrow;
    }
  }

  /// Get prediction for today
  Future<PredictionModel?> getTodaysPrediction({
    required String zoneId,
    bool useCache = true,
  }) async {
    final predictions = await getPredictions(
      zoneId: zoneId,
      date: DateTime.now(),
      useCache: useCache,
    );

    return predictions.isNotEmpty ? predictions.first : null;
  }

  /// Call Edge Function to generate new prediction
  ///
  /// This calls the predict-zone Edge Function with coordinates
  Future<PredictionModel> generatePrediction({
    required double latitude,
    required double longitude,
  }) async {
    try {
      debugPrint('[PredictionRepository] Calling Edge Function for prediction');

      final response = await _supabase.functions.invoke(
        'predict-zone',
        body: {'latitude': latitude, 'longitude': longitude},
      );

      if (response.data == null) {
        throw Exception('Edge Function returned no data');
      }

      // The Edge Function returns the prediction data
      // We need to fetch it from the database using the zone_id
      final zoneId = response.data['zone_id'] as String;

      final predictions = await getPredictions(
        zoneId: zoneId,
        useCache: false, // Force fresh data
      );

      if (predictions.isEmpty) {
        throw Exception('Prediction not found after generation');
      }

      debugPrint('[PredictionRepository] Generated new prediction');
      return predictions.first;
    } catch (e) {
      debugPrint('[PredictionRepository] Error generating prediction: $e');
      rethrow;
    }
  }

  /// Subscribe to realtime prediction updates for a zone
  ///
  /// Returns a stream of predictions that updates when data changes
  Stream<PredictionModel> subscribeToPredictions(String zoneId) {
    return _supabase
        .from('predictions')
        .stream(primaryKey: ['id'])
        .eq('zone_id', zoneId)
        .map((data) {
          if (data.isEmpty) {
            throw Exception('No predictions found');
          }

          // Get the most recent prediction
          final sorted = List<Map<String, dynamic>>.from(data)
            ..sort(
              (a, b) => DateTime.parse(
                b['created_at'] as String,
              ).compareTo(DateTime.parse(a['created_at'] as String)),
            );

          final prediction = PredictionModel.fromJson(sorted.first);

          // Cache the update
          _cache.cachePrediction(prediction);

          return prediction;
        });
  }

  /// Get predictions for multiple zones
  Future<Map<String, PredictionModel>> getPredictionsForZones({
    required List<String> zoneIds,
    DateTime? date,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final dateStr = targetDate.toIso8601String().split('T')[0];

      final response = await _supabase
          .from('predictions')
          .select()
          .in_('zone_id', zoneIds)
          .eq('date', dateStr)
          .order('created_at', ascending: false);

      final predictions = <String, PredictionModel>{};

      for (final json in response) {
        final prediction = PredictionModel.fromJson(json);
        // Keep only the most recent prediction per zone
        if (!predictions.containsKey(prediction.zoneId)) {
          predictions[prediction.zoneId] = prediction;
        }
      }

      debugPrint(
        '[PredictionRepository] Fetched predictions for ${predictions.length} zones',
      );
      return predictions;
    } catch (e) {
      debugPrint(
        '[PredictionRepository] Error fetching multiple predictions: $e',
      );
      rethrow;
    }
  }

  /// Clear cached predictions
  Future<void> clearCache() async {
    await _cache.clearPredictionCache();
    debugPrint('[PredictionRepository] Cache cleared');
  }
}

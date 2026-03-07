import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/prediction_model.dart';

/// Cache Service
///
/// Handles local caching of predictions for offline support
/// Uses SharedPreferences for simple key-value storage
class CacheService {
  static const String _predictionPrefix = 'prediction_';
  static const Duration _cacheExpiry = Duration(hours: 1);

  /// Cache a prediction
  Future<void> cachePrediction(PredictionModel prediction) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getPredictionKey(prediction.zoneId, prediction.date);

      final cacheData = {
        'prediction': prediction.toJson(),
        'cached_at': DateTime.now().toIso8601String(),
      };

      await prefs.setString(key, json.encode(cacheData));
      debugPrint('[CacheService] Cached prediction for ${prediction.zoneId}');
    } catch (e) {
      debugPrint('[CacheService] Error caching prediction: $e');
    }
  }

  /// Get cached prediction
  ///
  /// Returns null if not cached or expired
  Future<PredictionModel?> getCachedPrediction(
    String zoneId,
    DateTime date,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getPredictionKey(zoneId, date);

      final cachedString = prefs.getString(key);
      if (cachedString == null) {
        return null;
      }

      final cacheData = json.decode(cachedString) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(cacheData['cached_at'] as String);

      // Check if expired
      if (DateTime.now().difference(cachedAt) > _cacheExpiry) {
        debugPrint('[CacheService] Cache expired for $zoneId');
        await prefs.remove(key);
        return null;
      }

      final prediction = PredictionModel.fromJson(
        cacheData['prediction'] as Map<String, dynamic>,
      );

      debugPrint('[CacheService] Retrieved cached prediction for $zoneId');
      return prediction;
    } catch (e) {
      debugPrint('[CacheService] Error getting cached prediction: $e');
      return null;
    }
  }

  /// Clear all cached predictions
  Future<void> clearPredictionCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();

      for (final key in keys) {
        if (key.startsWith(_predictionPrefix)) {
          await prefs.remove(key);
        }
      }

      debugPrint('[CacheService] Cleared all prediction cache');
    } catch (e) {
      debugPrint('[CacheService] Error clearing cache: $e');
    }
  }

  /// Get prediction cache key
  String _getPredictionKey(String zoneId, DateTime date) {
    final dateStr = date.toIso8601String().split('T')[0];
    return '$_predictionPrefix${zoneId}_$dateStr';
  }

  /// Check if cache exists for zone and date
  Future<bool> hasCachedPrediction(String zoneId, DateTime date) async {
    final prediction = await getCachedPrediction(zoneId, date);
    return prediction != null;
  }
}

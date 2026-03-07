/// Prediction Model
/// 
/// Represents a fish availability prediction for a zone
class PredictionModel {
  final String id;
  final String zoneId;
  final DateTime date;
  final String availabilityLevel; // High, Medium, Low
  final double probabilityScore;
  final double sst;
  final double windSpeed;
  final double pressure;
  final double tide;
  final String moonPhase;
  final String? recommendedTimeWindow;
  final DateTime createdAt;
  
  PredictionModel({
    required this.id,
    required this.zoneId,
    required this.date,
    required this.availabilityLevel,
    required this.probabilityScore,
    required this.sst,
    required this.windSpeed,
    required this.pressure,
    required this.tide,
    required this.moonPhase,
    this.recommendedTimeWindow,
    required this.createdAt,
  });
  
  /// Create from database JSON
  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    return PredictionModel(
      id: json['id'] as String,
      zoneId: json['zone_id'] as String,
      date: DateTime.parse(json['date'] as String),
      availabilityLevel: json['availability_level'] as String,
      probabilityScore: (json['probability_score'] as num).toDouble(),
      sst: (json['sst'] as num).toDouble(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      pressure: (json['pressure'] as num).toDouble(),
      tide: (json['tide'] as num).toDouble(),
      moonPhase: json['moon_phase'] as String,
      recommendedTimeWindow: json['recommended_time_window'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'zone_id': zoneId,
      'date': date.toIso8601String().split('T')[0], // Date only
      'availability_level': availabilityLevel,
      'probability_score': probabilityScore,
      'sst': sst,
      'wind_speed': windSpeed,
      'pressure': pressure,
      'tide': tide,
      'moon_phase': moonPhase,
      'recommended_time_window': recommendedTimeWindow,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  /// Check if prediction is for today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }
  
  /// Get availability color
  String get availabilityColor {
    switch (availabilityLevel.toLowerCase()) {
      case 'high':
        return '#4CAF50'; // Green
      case 'medium':
        return '#FF9800'; // Orange
      case 'low':
        return '#F44336'; // Red
      default:
        return '#9E9E9E'; // Grey
    }
  }
  
  @override
  String toString() {
    return 'PredictionModel(id: $id, zone: $zoneId, level: $availabilityLevel, score: $probabilityScore)';
  }
}

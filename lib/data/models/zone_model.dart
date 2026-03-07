/// Zone Model
/// 
/// Represents a fishing zone
class ZoneModel {
  final String id;
  final double latitude;
  final double longitude;
  final String gridLabel;
  final DateTime createdAt;
  
  ZoneModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.gridLabel,
    required this.createdAt,
  });
  
  /// Create from database JSON
  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    return ZoneModel(
      id: json['id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      gridLabel: json['grid_label'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'grid_label': gridLabel,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  /// Format coordinates for display
  String get formattedCoordinates {
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }
  
  @override
  String toString() {
    return 'ZoneModel(id: $id, label: $gridLabel, coords: $formattedCoordinates)';
  }
}

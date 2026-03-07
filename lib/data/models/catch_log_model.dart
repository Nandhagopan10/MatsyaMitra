/// Catch Log Model
/// 
/// Represents a logged fish catch
class CatchLogModel {
  final String id;
  final String userId;
  final String zoneId;
  final String species;
  final double weight;
  final DateTime timestamp;
  final String? notes;
  final String? photoUrl;
  final List<String>? photoUrls;
  final DateTime createdAt;
  
  CatchLogModel({
    required this.id,
    required this.userId,
    required this.zoneId,
    required this.species,
    required this.weight,
    required this.timestamp,
    this.notes,
    this.photoUrl,
    this.photoUrls,
    required this.createdAt,
  });
  
  /// Create from database JSON
  factory CatchLogModel.fromJson(Map<String, dynamic> json) {
    return CatchLogModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      zoneId: json['zone_id'] as String,
      species: json['species'] as String,
      weight: (json['weight'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String?,
      photoUrl: json['photo_url'] as String?,
      photoUrls: json['photo_urls'] != null
          ? List<String>.from(json['photo_urls'] as List)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  /// Convert to JSON for insertion
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'zone_id': zoneId,
      'species': species,
      'weight': weight,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
      'photo_url': photoUrl,
      'photo_urls': photoUrls,
    };
  }
  
  /// Check if catch has photos
  bool get hasPhotos {
    return photoUrl != null || (photoUrls != null && photoUrls!.isNotEmpty);
  }
  
  /// Get all photo URLs
  List<String> get allPhotoUrls {
    final urls = <String>[];
    if (photoUrl != null) urls.add(photoUrl!);
    if (photoUrls != null) urls.addAll(photoUrls!);
    return urls;
  }
  
  /// Format weight with unit
  String get formattedWeight {
    return '${weight.toStringAsFixed(2)} kg';
  }
  
  @override
  String toString() {
    return 'CatchLogModel(id: $id, species: $species, weight: $weight kg)';
  }
}
